//
//  WindowFramePersistence.swift
//  BlissUI
//
//  Saves a window's frame as it moves and resizes, and restores it on launch.
//

import AppKit
import SwiftUI

/// Notification observers removed together (when their view leaves its window
/// or goes away).
nonisolated final class WindowObserverTokens: @unchecked Sendable {
    private let lock = NSLock()
    private var tokens: [NSObjectProtocol] = []

    func add(_ token: NSObjectProtocol) {
        lock.lock()
        tokens.append(token)
        lock.unlock()
    }

    func removeAll() {
        lock.lock()
        let removing = tokens
        tokens = []
        lock.unlock()
        removing.forEach(NotificationCenter.default.removeObserver)
    }
}

/// Saves and restores a window's frame while `BlissAppearance.Keys.saveWindowLocation`
/// is on (the default). A saved frame that's no longer on any screen is ignored.
struct WindowFramePersistence: NSViewRepresentable {
    @AppStorage(BlissAppearance.Keys.saveWindowLocation) private var saveWindowLocation = true

    /// The `UserDefaults` key the frame is stored under; give each window its own.
    var frameKey = BlissAppearance.Keys.mainWindowFrame

    func makeNSView(context: Context) -> PersistenceView {
        PersistenceView(frameKey: frameKey)
    }

    func updateNSView(_ nsView: PersistenceView, context: Context) {
        nsView.savesFrame = saveWindowLocation
    }

    final class PersistenceView: NSView {
        /// The keys each window has had its frame back from. That's once, however
        /// often the view leaves the window, or SwiftUI makes a new one in it, as
        /// `.blissTheme()` does when the appearance changes.
        private static let restoredKeys = NSMapTable<NSWindow, NSMutableSet>.weakToStrongObjects()

        var savesFrame = true
        private let frameKey: String
        /// A closed window isn't saved until it's open again. A `Window` scene
        /// opens the same one, with this view still in it.
        private var isClosed = false
        private let observers = WindowObserverTokens()

        init(frameKey: String) {
            self.frameKey = frameKey
            super.init(frame: .zero)
        }

        @available(*, unavailable)
        required init?(coder: NSCoder) { fatalError("init(coder:) has not been implemented") }

        deinit { observers.removeAll() }

        /// Starts here, not from `makeNSView`: a turn of the main queue after the
        /// view is made it may not be in its window yet, and that window's frame
        /// was never restored or saved.
        override func viewDidMoveToWindow() {
            super.viewDidMoveToWindow()
            observers.removeAll()
            guard window != nil else { return }
            // Not right away: SwiftUI sets a new window's own frame just after its
            // content joins it.
            DispatchQueue.main.async { self.keepFrame() }
        }

        private func keepFrame() {
            guard let window else { return }
            isClosed = false
            let restoredKeys = Self.restoredKeys.object(forKey: window) ?? NSMutableSet()
            Self.restoredKeys.setObject(restoredKeys, forKey: window)
            if restoredKeys.contains(frameKey) {
                // It may have moved while there was no view to see it.
                saveFrame()
            } else {
                restoredKeys.add(frameKey)
                restoreFrame(of: window)
            }

            observers.removeAll()
            for name in [NSWindow.didMoveNotification, NSWindow.didResizeNotification] {
                observers.add(NotificationCenter.default.addObserver(
                    forName: name,
                    object: window,
                    queue: .main
                ) { [weak self] _ in
                    MainActor.assumeIsolated { self?.saveFrame() }
                })
            }
            observers.add(NotificationCenter.default.addObserver(
                forName: NSWindow.willCloseNotification,
                object: window,
                queue: .main
            ) { [weak self] _ in
                MainActor.assumeIsolated { self?.isClosed = true }
            })
        }

        private func restoreFrame(of window: NSWindow) {
            guard savesFrame, let frameString = UserDefaults.standard.string(forKey: frameKey) else { return }
            let frame = NSRectFromString(frameString)
            // Validate the frame is on a visible screen
            if NSScreen.screens.contains(where: { $0.visibleFrame.intersects(frame) }) {
                window.setFrame(frame, display: true)
            }
        }

        private func saveFrame() {
            guard savesFrame, let window else { return }
            if window.isVisible { isClosed = false }
            guard !isClosed else { return }
            UserDefaults.standard.set(NSStringFromRect(window.frame), forKey: frameKey)
        }
    }
}

extension View {
    /// Restores this window's last frame and saves it as it moves and resizes.
    /// Give each kind of window its own `key`.
    public func persistsWindowFrame(key: String = BlissAppearance.Keys.mainWindowFrame) -> some View {
        background { WindowFramePersistence(frameKey: key) }
    }
}
