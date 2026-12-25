import AppKit
import SwiftUI
import Testing
@testable import BlissUI

/// What finds the window it's in, when SwiftUI makes the view before the window has it.
@MainActor
@Suite struct WindowLookupTests {
    init() {
        _ = NSApplication.shared
    }

    /// Putting a window back where it was takes a screen for it to be on.
    nonisolated private static let hasScreen: ConditionTrait = .enabled("There's no screen") { !NSScreen.screens.isEmpty }

    private func makeWindow() -> NSWindow {
        let window = NSWindow(contentRect: NSRect(x: 200, y: 200, width: 400, height: 300), styleMask: [.titled, .closable, .resizable], backing: .buffered, defer: true)
        window.isReleasedWhenClosed = false
        return window
    }

    /// Lets what's waiting on the main queue run, and what that puts there.
    private func runMainQueue() async {
        for _ in 0..<3 {
            await withCheckedContinuation { continuation in DispatchQueue.main.async { continuation.resume() } }
        }
    }

    /// A view that's been made, and whose first turn of the main queue has gone by, without a window.
    private func hostWithoutWindow(_ view: some View) async -> NSView {
        let host = NSHostingView(rootView: view.frame(maxWidth: .infinity, maxHeight: .infinity))
        host.frame = NSRect(x: 0, y: 0, width: 400, height: 300)
        host.layoutSubtreeIfNeeded()
        await runMainQueue()
        return host
    }

    @Test func aWindowJoinedLateIsFound() async {
        var foundWindows: [NSWindow] = []
        let window = makeWindow(), host = await hostWithoutWindow(Color.clear.onWindow { foundWindows.append($0) })
        #expect(foundWindows.isEmpty)
        window.contentView = host
        await runMainQueue()
        #expect(foundWindows.last === window)
    }

    @Test(hasScreen) func aWindowJoinedLateGetsItsPlaceBack() async {
        let key = "test.windowFrame.\(UUID().uuidString)", savedFrame = NSRect(x: 240, y: 260, width: 520, height: 410)
        defer { UserDefaults.standard.removeObject(forKey: key) }
        UserDefaults.standard.set(NSStringFromRect(savedFrame), forKey: key)
        let window = makeWindow(), host = await hostWithoutWindow(Color.clear.persistsWindowFrame(key: key))
        window.contentView = host
        // As SwiftUI does, just after the content joins its window.
        window.setFrame(NSRect(x: 180, y: 190, width: 450, height: 350), display: false)
        await runMainQueue()
        #expect(window.frame == savedFrame)
        window.setFrameOrigin(NSPoint(x: 300, y: 220))
        #expect(UserDefaults.standard.string(forKey: key).map(NSRectFromString)?.origin == NSPoint(x: 300, y: 220))
    }

    @Test func aWindowIsFoundAgainOnUpdatesAndInTheNextWindow() async {
        var foundWindows: [NSWindow] = []
        let first = makeWindow(), second = makeWindow()
        let host = NSHostingView(rootView: Color.clear.onWindow { foundWindows.append($0) })
        first.contentView = host
        host.layoutSubtreeIfNeeded()
        await runMainQueue()
        #expect(foundWindows.last === first)
        // The closure of the latest update is the one that runs.
        foundWindows = []
        var updatedWindows: [NSWindow] = []
        host.rootView = Color.clear.onWindow { updatedWindows.append($0) }
        host.layoutSubtreeIfNeeded()
        await runMainQueue()
        #expect(updatedWindows.last === first)
        second.contentView = host
        await runMainQueue()
        #expect(updatedWindows.last === second)
        #expect(foundWindows.isEmpty)
    }

    /// The view itself, whose window is put in and taken away by hand.
    private func withSavedFrame(_ savedFrame: NSRect = NSRect(x: 240, y: 260, width: 520, height: 410), _ body: (_ key: String, _ savedFrame: NSRect) async -> Void) async {
        let key = "test.windowFrame.\(UUID().uuidString)"
        UserDefaults.standard.set(NSStringFromRect(savedFrame), forKey: key)
        await body(key, savedFrame)
        UserDefaults.standard.removeObject(forKey: key)
    }

    private func frameSaved(under key: String) -> NSRect? {
        UserDefaults.standard.string(forKey: key).map(NSRectFromString)
    }

    @Test(hasScreen) func aWindowIsPutBackOnlyOnce() async {
        await withSavedFrame { key, savedFrame in
            let window = makeWindow(), view = WindowFramePersistence.PersistenceView(frameKey: key)
            window.contentView?.addSubview(view)
            await runMainQueue()
            #expect(window.frame == savedFrame)

            // Out of the window nothing is saved, and back in it the window stays where it is.
            view.removeFromSuperview()
            window.setFrameOrigin(NSPoint(x: 300, y: 220))
            #expect(frameSaved(under: key) == savedFrame)
            window.contentView?.addSubview(view)
            await runMainQueue()
            #expect(window.frame.origin == NSPoint(x: 300, y: 220))
            window.setFrameOrigin(NSPoint(x: 310, y: 230))
            #expect(frameSaved(under: key)?.origin == NSPoint(x: 310, y: 230))
        }
    }

    @Test(hasScreen) func aNewViewInTheSameWindowLeavesItWhereItIs() async {
        await withSavedFrame { key, savedFrame in
            let window = makeWindow(), view = WindowFramePersistence.PersistenceView(frameKey: key)
            window.contentView?.addSubview(view)
            await runMainQueue()
            #expect(window.frame == savedFrame)

            // Rebuilt by an appearance change, and moved before the new view has looked.
            view.removeFromSuperview()
            window.contentView?.addSubview(WindowFramePersistence.PersistenceView(frameKey: key))
            window.setFrameOrigin(NSPoint(x: 300, y: 220))
            await runMainQueue()
            #expect(window.frame.origin == NSPoint(x: 300, y: 220))
            #expect(frameSaved(under: key)?.origin == NSPoint(x: 300, y: 220))
        }
    }

    @Test(hasScreen) func aViewThatMovesToAnotherWindowKeepsThatOnesPlace() async {
        await withSavedFrame { key, savedFrame in
            let first = makeWindow(), second = makeWindow(), view = WindowFramePersistence.PersistenceView(frameKey: key)
            first.contentView?.addSubview(view)
            await runMainQueue()
            second.contentView?.addSubview(view)
            await runMainQueue()
            #expect(second.frame == savedFrame)
            first.setFrameOrigin(NSPoint(x: 100, y: 100))
            #expect(frameSaved(under: key) == savedFrame)
            second.setFrameOrigin(NSPoint(x: 320, y: 240))
            #expect(frameSaved(under: key)?.origin == NSPoint(x: 320, y: 240))
        }
    }

    @Test func aWindowIsLeftAloneWithTheSettingOff() async {
        await withSavedFrame { key, savedFrame in
            let window = makeWindow(), view = WindowFramePersistence.PersistenceView(frameKey: key), frame = window.frame
            view.savesFrame = false
            window.contentView?.addSubview(view)
            await runMainQueue()
            #expect(window.frame == frame)
            window.setFrameOrigin(NSPoint(x: 300, y: 220))
            #expect(frameSaved(under: key) == savedFrame)
            // It takes effect in windows that are open.
            view.savesFrame = true
            window.setFrameOrigin(NSPoint(x: 310, y: 230))
            #expect(frameSaved(under: key)?.origin == NSPoint(x: 310, y: 230))
        }
    }

    @Test func theSettingReachesAnOpenWindow() async throws {
        let suiteName = "test.windowFrame.\(UUID().uuidString)"
        let settings = try #require(UserDefaults(suiteName: suiteName))
        defer { settings.removePersistentDomain(forName: suiteName) }
        await withSavedFrame { key, savedFrame in
            settings.set(false, forKey: BlissAppearance.Keys.saveWindowLocation)
            let window = makeWindow(), host = NSHostingView(rootView: Color.clear.persistsWindowFrame(key: key).defaultAppStorage(settings))
            window.contentView = host
            host.layoutSubtreeIfNeeded()
            await runMainQueue()
            window.setFrameOrigin(NSPoint(x: 300, y: 220))
            #expect(frameSaved(under: key) == savedFrame)
            settings.set(true, forKey: BlissAppearance.Keys.saveWindowLocation)
            await runMainQueue()
            host.layoutSubtreeIfNeeded()
            window.setFrameOrigin(NSPoint(x: 310, y: 230))
            #expect(frameSaved(under: key)?.origin == NSPoint(x: 310, y: 230))
        }
    }

    @Test func aFrameThatsOffEveryScreenIsIgnored() async {
        await withSavedFrame(NSRect(x: -90_000, y: -90_000, width: 500, height: 400)) { key, _ in
            let window = makeWindow(), view = WindowFramePersistence.PersistenceView(frameKey: key), frame = window.frame
            window.contentView?.addSubview(view)
            await runMainQueue()
            #expect(window.frame == frame)
        }
    }

    @Test func aClosedWindowIsntSavedOrKept() async {
        await withSavedFrame { key, savedFrame in
            weak var closedWindow: NSWindow?
            await {
                let window = makeWindow()
                closedWindow = window
                window.contentView?.addSubview(WindowFramePersistence.PersistenceView(frameKey: key))
                await runMainQueue()
                window.close()
                window.setFrameOrigin(NSPoint(x: 300, y: 220))
            }()
            await runMainQueue()
            #expect(frameSaved(under: key) == savedFrame)
            #expect(closedWindow == nil)
        }
    }

    @Test(hasScreen) func aWindowThatsOpenedAgainIsSaved() async {
        await withSavedFrame { key, savedFrame in
            let window = makeWindow()
            window.alphaValue = 0
            window.ignoresMouseEvents = true
            window.contentView?.addSubview(WindowFramePersistence.PersistenceView(frameKey: key))
            await runMainQueue()
            window.orderBack(nil)
            window.close()
            window.setFrameOrigin(NSPoint(x: 300, y: 220))
            #expect(frameSaved(under: key) == savedFrame)
            window.orderBack(nil)
            window.setFrameOrigin(NSPoint(x: 310, y: 230))
            #expect(frameSaved(under: key)?.origin == NSPoint(x: 310, y: 230))
            window.close()
        }
    }

    /// What a `Window` scene does when it's closed and opened again: its content
    /// disappears and appears, in the window it was in.
    @Test func aWindowThatsOpenedAgainHasItsSheetsAndToasts() async {
        let toastService = ToastService.shared, presenter = AppSheetPresenter.shared, window = makeWindow()
        let host = NSHostingView(rootView: Color.clear.appSheetHost().globalToast())
        window.alphaValue = 0
        window.ignoresMouseEvents = true
        window.contentView = host
        window.orderBack(nil)
        await runMainQueue()
        #expect(presenter.hostWindows.windowNumbers.contains(window.windowNumber))
        #expect(toastService.hostWindows.windowNumbers.contains(window.windowNumber))
        window.contentView = nil
        await runMainQueue()
        #expect(!presenter.hostWindows.windowNumbers.contains(window.windowNumber))
        #expect(!toastService.hostWindows.windowNumbers.contains(window.windowNumber))
        window.contentView = host
        await runMainQueue()
        #expect(presenter.hostWindows.windowNumbers.contains(window.windowNumber))
        #expect(toastService.hostWindows.windowNumbers.contains(window.windowNumber))
        window.close()
    }

    @Test func aFormPutInItsScrollViewLateFindsIt() async {
        let target = FormScrollTarget(), window = makeWindow(), scrollView = NSScrollView(), form = NSView()
        form.addSubview(EnclosingScrollViewBinder.BinderView(target: target))
        await runMainQueue()
        #expect(target.scrollView == nil)
        scrollView.documentView = form
        window.contentView?.addSubview(scrollView)
        #expect(target.scrollView === scrollView)
    }
}
