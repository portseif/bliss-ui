import AppKit
import SwiftUI
import Testing
@testable import BlissUI

/// What makes a hidden-title-bar window draggable or not, and that it leaves a window that's going
/// away alone.
@MainActor
@Suite struct WindowDragExclusionTests {
    init() {
        _ = NSApplication.shared
    }

    private func makeWindow() -> NSWindow {
        let window = NSWindow(contentRect: NSRect(x: 0, y: 0, width: 200, height: 200), styleMask: [.titled, .closable], backing: .buffered, defer: true)
        window.isReleasedWhenClosed = false
        return window
    }

    /// SwiftUI updates its views once more as their window is freed, when the caret leaves it. A weak
    /// reference made to the window then aborts the app, so this runs in a process of its own.
    @Test func updatesWhileTheWindowIsFreedDoNotCrash() async {
        await #expect(processExitsWith: .success) {
            await MainActor.run {
                _ = NSApplication.shared
                for hasSheet in [false, true] {
                    LastUpdateView.updatedWindowBeingFreed = false
                    autoreleasepool {
                        let window = NSWindow(contentRect: NSRect(x: 0, y: 0, width: 200, height: 200), styleMask: [.titled], backing: .buffered, defer: true)
                        window.isReleasedWhenClosed = false
                        window.contentView?.addSubview(LastUpdateView(hasSheet: hasSheet))
                    }
                    precondition(LastUpdateView.updatedWindowBeingFreed)
                }
            }
        }
    }

    @Test func aWindowStaysPutWhileTheCursorIsOverAControl() {
        let window = makeWindow(), exclusion = WindowDragExclusion()
        exclusion.enterNoDrag(window)
        exclusion.enterNoDrag(window)
        #expect(!window.isMovable)
        exclusion.exitNoDrag(window)
        #expect(!window.isMovable)
        exclusion.exitNoDrag(window)
        #expect(window.isMovable)
    }

    @Test func aSheetMakesTheWindowMovableOverAControl() {
        let window = makeWindow(), exclusion = WindowDragExclusion()
        exclusion.enterNoDrag(window)
        exclusion.setModalDraggable(window, true)
        #expect(window.isMovable)
        exclusion.setModalDraggable(window, false)
        #expect(!window.isMovable)
        exclusion.exitNoDrag(window)
        #expect(window.isMovable)
    }

    @Test func aWindowForgetsASheetWhoseViewIsGone() {
        let window = makeWindow(), sheetView = WindowModalDraggable.OverrideView()
        window.contentView?.addSubview(sheetView)
        sheetView.apply(active: true)
        sheetView.removeFromSuperview()
        WindowDragExclusion.shared.enterNoDrag(window)
        #expect(!window.isMovable)
        WindowDragExclusion.shared.exitNoDrag(window)
    }

    @Test func aWindowKeptStillByTheAppIsLeftAlone() {
        let window = makeWindow(), exclusion = WindowDragExclusion()
        window.isMovable = false
        exclusion.setModalDraggable(window, false)
        #expect(!window.isMovable)
    }
}

/// Stands in for SwiftUI's last update: BlissUI's view is updated as the window lets go of its views.
private final class LastUpdateView: NSView {
    static var updatedWindowBeingFreed = false
    private let sheetView = WindowModalDraggable.OverrideView()
    private let hasSheet: Bool

    init(hasSheet: Bool) {
        self.hasSheet = hasSheet
        super.init(frame: .zero)
        addSubview(sheetView)
        sheetView.apply(active: hasSheet)
    }

    required init?(coder: NSCoder) { nil }

    override func viewWillMove(toWindow newWindow: NSWindow?) {
        super.viewWillMove(toWindow: newWindow)
        guard newWindow == nil, sheetView.window != nil else { return }
        sheetView.apply(active: hasSheet)
        Self.updatedWindowBeingFreed = true
    }
}
