//
//  OverlayHostWindows.swift
//  BlissUI
//
//  Which windows have an overlay host (`.appSheetHost()`, `.globalToast()`)
//  and which of them an app-wide overlay should land in. The sheet presenter
//  and the toast service are app-wide singletons, so in an app with several
//  windows each host has to know which presentations are its own.
//

import AppKit

/// The windows that host one kind of overlay, by host. A host registers once
/// its view knows its window and unregisters when it leaves.
struct OverlayHostWindows {
    private var windowNumberByHostID: [UUID: Int] = [:]

    var windowNumbers: Set<Int> { Set(windowNumberByHostID.values) }

    func windowNumber(forHostID hostID: UUID) -> Int? {
        windowNumberByHostID[hostID]
    }

    /// The hosts in one window.
    func hostIDs(inWindowNumber windowNumber: Int) -> [UUID] {
        windowNumberByHostID.compactMap { $0.value == windowNumber ? $0.key : nil }
    }

    mutating func register(hostID: UUID, windowNumber: Int) {
        windowNumberByHostID[hostID] = windowNumber
    }

    mutating func unregister(hostID: UUID) {
        windowNumberByHostID[hostID] = nil
    }

    /// The hosted window an overlay with no window of its own should show in:
    /// the key window, the main window, then the frontmost — each only if it
    /// has a host. With no window to go on and several hosts, nil (show it in
    /// every host).
    @MainActor
    func preferredWindowNumber() -> Int? {
        Self.preferredWindowNumber(
            among: windowNumbers,
            keyWindowNumber: NSApp.keyWindow.map(Self.topLevelWindow)?.windowNumber,
            mainWindowNumber: NSApp.mainWindow.map(Self.topLevelWindow)?.windowNumber,
            frontToBackWindowNumbers: NSApp.orderedWindows.map(\.windowNumber)
        )
    }

    /// The choice itself, apart from AppKit, so it can be tested.
    static func preferredWindowNumber(
        among hostedWindowNumbers: Set<Int>,
        keyWindowNumber: Int?,
        mainWindowNumber: Int?,
        frontToBackWindowNumbers: [Int]
    ) -> Int? {
        if let keyWindowNumber, hostedWindowNumbers.contains(keyWindowNumber) { return keyWindowNumber }
        if let mainWindowNumber, hostedWindowNumbers.contains(mainWindowNumber) { return mainWindowNumber }
        if let frontmost = frontToBackWindowNumbers.first(where: hostedWindowNumbers.contains) { return frontmost }
        return hostedWindowNumbers.count == 1 ? hostedWindowNumbers.first : nil
    }

    /// A floating menu or tooltip panel is its own key window; the overlay
    /// belongs to the window it floats over.
    @MainActor
    private static func topLevelWindow(_ window: NSWindow) -> NSWindow {
        var current = window
        while let parent = current.parent ?? current.sheetParent { current = parent }
        return current
    }
}
