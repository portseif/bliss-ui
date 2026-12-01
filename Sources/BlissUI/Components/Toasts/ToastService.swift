//
//  ToastService.swift
//  BlissUI
//
//  The app-wide toast stack. Show, update, dismiss and cancel toasts here;
//  `.globalToast()` at the window root draws them. In an app with several
//  windows each toast shows in one: the window the user is in when it appears.
//

import Observation
import SwiftUI

// MARK: - Global Toast Service

/// Centralized service for showing toast notifications at the app window level.
/// Toasts STACK: each new one goes on top of the deck (index 0 is the front
/// card), and showing a toast with an id that's already up updates it in place
/// — that's how a progress toast ticks. An operation that shows progress
/// dismisses its own toast when it ends (`dismiss(id:)`), usually from a
/// `defer`, since its result arrives as a separate toast.
@MainActor
@Observable
public class ToastService {
    public static let shared = ToastService()

    /// Newest first: index 0 is the front card of the stack.
    public private(set) var toasts: [ToastData] = []
    /// Toasts whose underlying operation can be cancelled from their ×.
    private(set) var cancellableToastIDs: Set<UUID> = []
    /// The window each toast shows in, by window number. A toast missing here
    /// (shown before any host knew its window) shows in every window.
    private(set) var targetWindowNumbers: [UUID: Int] = [:]
    /// The windows with a `.globalToast()` host.
    private(set) var hostWindows = OverlayHostWindows()

    /// The most toasts kept at once. Past it the oldest finished one goes; a
    /// running operation's toast only goes when every toast is one.
    public static let maxToasts = 5

    /// How long a success or info toast stays up — the one home for the delay
    /// `show`, `.toast(_:)` and `.globalToast()` share.
    public nonisolated static let defaultAutoDismissDelay: TimeInterval = 3.0

    // Bookkeeping no view reads, so it isn't observed.
    @ObservationIgnored private var autoDismissTasks: [UUID: Task<Void, Never>] = [:]
    /// Actions that cancel the operation feeding a toast (e.g. an in-flight upload).
    @ObservationIgnored private var cancelHandlers: [UUID: () -> Void] = [:]
    /// While the pointer is over the stack, toasts that run out of time wait
    /// here instead of leaving from under it.
    @ObservationIgnored private var isPaused = false
    @ObservationIgnored private var expiredWhilePaused: Set<UUID> = []

    private init() {}

    /// Puts `toast` on top of the stack, or updates it in place when a toast with
    /// its id is already up. Success and info toasts leave after
    /// `autoDismissDelay`; pass `autoDismiss` to force that on or off.
    public func show(_ toast: ToastData, autoDismissDelay: TimeInterval = ToastService.defaultAutoDismissDelay, autoDismiss: Bool? = nil) {
        if let index = toasts.firstIndex(where: { $0.id == toast.id }) {
            // A progress tick updates in place; announce only when it turns into a result.
            if toasts[index].style.isOngoing && !toast.style.isOngoing { announce(toast) }
            toasts[index] = toast
        } else {
            toasts.insert(toast, at: 0)
            // It lands in the window the user is in, and stays there.
            if let windowNumber = hostWindows.preferredWindowNumber() {
                targetWindowNumbers[toast.id] = windowNumber
            }
            trimToLimit()
            announce(toast)
        }

        autoDismissTasks.removeValue(forKey: toast.id)?.cancel()
        expiredWhilePaused.remove(toast.id)

        // Auto-dismiss success/info toasts by default; callers can force it on/off
        // (e.g. a persistent "Update ready · Review" toast passes `false`).
        let shouldAutoDismiss = autoDismiss ?? (toast.style == .success || toast.style == .info)
        guard shouldAutoDismiss else { return }
        let id = toast.id
        autoDismissTasks[id] = Task { [weak self] in
            try? await Task.sleep(nanoseconds: UInt64(autoDismissDelay * 1_000_000_000))
            guard !Task.isCancelled, let self else { return }
            if self.isPaused {
                self.expiredWhilePaused.insert(id)
            } else {
                self.dismiss(id: id)
            }
        }
    }

    /// VoiceOver reads the toast out: it's the only place a background
    /// operation's result lands, and nothing moves focus to it.
    private func announce(_ toast: ToastData) {
        let text = [toast.title, toast.message].filter { !$0.isEmpty }.joined(separator: ". ")
        guard !text.isEmpty, let window = NSApp.mainWindow ?? NSApp.keyWindow else { return }
        let priority: NSAccessibilityPriorityLevel = (toast.style == .error || toast.style == .warning) ? .high : .medium
        NSAccessibility.post(
            element: window,
            notification: .announcementRequested,
            userInfo: [.announcement: text, .priority: priority.rawValue]
        )
    }

    public func showSuccess(title: String, message: String, icon: String? = nil, actions: [ToastAction] = []) {
        show(.success(title: title, message: message, icon: icon, actions: actions))
    }

    public func showError(title: String, message: String, icon: String? = nil, fullMessage: String? = nil, actions: [ToastAction] = []) {
        show(.error(title: title, message: message, icon: icon, fullMessage: fullMessage, actions: actions))
    }

    public func showInfo(title: String, message: String, icon: String? = nil, actions: [ToastAction] = []) {
        show(.info(title: title, message: message, icon: icon, actions: actions))
    }

    /// A completed-with-skips toast (amber); it stays up until dismissed.
    public func showWarning(title: String, message: String, icon: String? = nil, fullMessage: String? = nil, failures: [ToastFailure] = [], totalItems: Int? = nil, actions: [ToastAction] = []) {
        show(.warning(title: title, message: message, icon: icon, fullMessage: fullMessage, failures: failures, totalItems: totalItems, actions: actions))
    }

    /// An indeterminate in-progress toast; the caller takes it down with
    /// `dismiss(id:)` (pass the toast's id through `ToastData.inProgress`).
    public func showInProgress(title: String, message: String, icon: String? = nil, startedAt: Date? = nil) {
        var toast = ToastData.inProgress(title: title, message: message, icon: icon)
        toast.startedAt = startedAt
        show(toast)
    }

    public func showProgress(title: String, message: String, progress: Double, icon: String? = nil) {
        show(.progress(title: title, message: message, progress: progress, icon: icon))
    }

    /// Takes one toast off the stack (no-op if it's already gone).
    public func dismiss(id: UUID) {
        autoDismissTasks.removeValue(forKey: id)?.cancel()
        cancelHandlers[id] = nil
        cancellableToastIDs.remove(id)
        expiredWhilePaused.remove(id)
        targetWindowNumbers[id] = nil
        toasts.removeAll { $0.id == id }
        // The last toast closed under the pointer: the stack goes away without a
        // hover exit, so nothing would lift the pause for the toasts that follow.
        if toasts.isEmpty {
            isPaused = false
            expiredWhilePaused.removeAll()
        }
    }

    /// Holds expiring toasts while the pointer is over the stack; letting go
    /// dismisses the ones whose time ran out meanwhile.
    func setPaused(_ paused: Bool) {
        isPaused = paused
        guard !paused else { return }
        for id in expiredWhilePaused {
            dismiss(id: id)
        }
    }

    // MARK: - Windows

    func registerHost(_ hostID: UUID, windowNumber: Int) {
        // Re-registering the same window would still notify every host.
        guard hostWindows.windowNumber(forHostID: hostID) != windowNumber else { return }
        hostWindows.register(hostID: hostID, windowNumber: windowNumber)
    }

    func unregisterHost(_ hostID: UUID) {
        guard hostWindows.windowNumber(forHostID: hostID) != nil else { return }
        hostWindows.unregister(hostID: hostID)
    }

    /// The toasts the host in window `windowNumber` draws, front first. A toast
    /// whose window has closed moves to the window the user is in.
    func toasts(forWindowNumber windowNumber: Int?) -> [ToastData] {
        let hostedWindowNumbers = hostWindows.windowNumbers
        let needsFallback = toasts.contains { toast in
            targetWindowNumbers[toast.id].map { !hostedWindowNumbers.contains($0) } ?? false
        }
        let fallbackWindowNumber = needsFallback ? hostWindows.preferredWindowNumber() : nil
        return toasts.filter { toast in
            Self.isShown(targetWindowNumber: targetWindowNumbers[toast.id], inWindowNumber: windowNumber,
                         hostedWindowNumbers: hostedWindowNumbers, fallbackWindowNumber: fallbackWindowNumber)
        }
    }

    /// Whether a toast aimed at `targetWindowNumber` shows in the host in
    /// window `windowNumber`.
    static func isShown(
        targetWindowNumber: Int?,
        inWindowNumber windowNumber: Int?,
        hostedWindowNumbers: Set<Int>,
        fallbackWindowNumber: Int?
    ) -> Bool {
        guard let targetWindowNumber else { return true }
        if hostedWindowNumbers.contains(targetWindowNumber) { return targetWindowNumber == windowNumber }
        return fallbackWindowNumber == nil || fallbackWindowNumber == windowNumber
    }

    private func trimToLimit() {
        while toasts.count > Self.maxToasts, let oldest = toasts.last(where: { !$0.style.isInProgress }) ?? toasts.last {
            dismiss(id: oldest.id)
        }
    }

    // MARK: - Cancellable operations

    /// Register a cancel action for the operation feeding `toastId`. While set, the
    /// toast shows an × that runs `handler` (after a confirmation).
    public func registerCancel(for toastId: UUID, handler: @escaping () -> Void) {
        cancelHandlers[toastId] = handler
        cancellableToastIDs.insert(toastId)
    }

    /// Clear the cancel action for `toastId`.
    public func clearCancel(for toastId: UUID) {
        cancelHandlers[toastId] = nil
        cancellableToastIDs.remove(toastId)
    }

    public func isCancellable(_ toastId: UUID) -> Bool {
        cancellableToastIDs.contains(toastId)
    }

    /// Run the registered cancel action for `toastId`, if any.
    public func cancel(_ toastId: UUID) {
        let handler = cancelHandlers[toastId]
        clearCancel(for: toastId)
        handler?()
    }
}
