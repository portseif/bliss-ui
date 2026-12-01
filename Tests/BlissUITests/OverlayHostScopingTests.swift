import AppKit
import SwiftUI
import Testing
@testable import BlissUI

/// Sheets and toasts come from app-wide singletons; these check each window's
/// host only draws its own.
@MainActor
@Suite struct OverlayHostScopingTests {
    init() {
        // The presenter reads `NSApp` (the current event, the key window).
        _ = NSApplication.shared
    }

    // MARK: - Which window an overlay lands in

    @Test func preferredWindowIsTheKeyWindowWhenItHasAHost() {
        let windowNumber = OverlayHostWindows.preferredWindowNumber(
            among: [10, 20], keyWindowNumber: 20, mainWindowNumber: 10, frontToBackWindowNumbers: [10, 20])
        #expect(windowNumber == 20)
    }

    @Test func preferredWindowSkipsAKeyWindowWithoutAHost() {
        // Settings is key but has no host: the main window takes it, then the frontmost.
        #expect(OverlayHostWindows.preferredWindowNumber(
            among: [10, 20], keyWindowNumber: 99, mainWindowNumber: 10, frontToBackWindowNumbers: [20, 10]) == 10)
        #expect(OverlayHostWindows.preferredWindowNumber(
            among: [10, 20], keyWindowNumber: 99, mainWindowNumber: nil, frontToBackWindowNumbers: [99, 20, 10]) == 20)
    }

    @Test func preferredWindowFallsBackToALoneHostOrToNone() {
        #expect(OverlayHostWindows.preferredWindowNumber(
            among: [10], keyWindowNumber: nil, mainWindowNumber: nil, frontToBackWindowNumbers: []) == 10)
        #expect(OverlayHostWindows.preferredWindowNumber(
            among: [10, 20], keyWindowNumber: nil, mainWindowNumber: nil, frontToBackWindowNumbers: []) == nil)
        #expect(OverlayHostWindows.preferredWindowNumber(
            among: [], keyWindowNumber: 10, mainWindowNumber: 10, frontToBackWindowNumbers: [10]) == nil)
    }

    // MARK: - Sheets

    private func entry(hostID: UUID?, windowNumber: Int?) -> AppSheetPresenter.Entry {
        var entry = AppSheetPresenter.Entry(id: UUID(), make: { AnyView(EmptyView()) }, onDismiss: {})
        entry.hostID = hostID
        entry.windowNumber = windowNumber
        return entry
    }

    @Test func openSheetsCoverWhatsBehindThem() {
        let lower = UUID()
        let upper = UUID()
        // The window's own content: covered by any open sheet.
        #expect(AppSheetPresenter.covers(viewInSheet: nil, openSheetIDs: [lower]))
        #expect(!AppSheetPresenter.covers(viewInSheet: nil, openSheetIDs: []))
        // Inside a sheet: covered only by one stacked above it.
        #expect(AppSheetPresenter.covers(viewInSheet: lower, openSheetIDs: [lower, upper]))
        #expect(!AppSheetPresenter.covers(viewInSheet: upper, openSheetIDs: [lower, upper]))
        #expect(!AppSheetPresenter.covers(viewInSheet: UUID(), openSheetIDs: [lower]))
    }

    @Test func sheetBelongsToTheHostItWasPresentedUnder() {
        let boardHost = UUID()
        let settingsHost = UUID()
        let sheet = entry(hostID: boardHost, windowNumber: nil)
        #expect(sheet.belongs(toHostID: boardHost, windowNumber: 10, hostedWindowNumbers: [10, 20], fallbackWindowNumber: nil))
        #expect(!sheet.belongs(toHostID: settingsHost, windowNumber: 20, hostedWindowNumbers: [10, 20], fallbackWindowNumber: nil))
    }

    @Test func hostlessSheetBelongsToItsWindow() {
        let sheet = entry(hostID: nil, windowNumber: 10)
        #expect(sheet.belongs(toHostID: UUID(), windowNumber: 10, hostedWindowNumbers: [10, 20], fallbackWindowNumber: nil))
        #expect(!sheet.belongs(toHostID: UUID(), windowNumber: 20, hostedWindowNumbers: [10, 20], fallbackWindowNumber: nil))
        // Its window lost its host: the fallback window takes it.
        #expect(sheet.belongs(toHostID: UUID(), windowNumber: 20, hostedWindowNumbers: [20], fallbackWindowNumber: 20))
        // Nothing known about its window: every host shows it, as before scoping.
        #expect(entry(hostID: nil, windowNumber: nil)
            .belongs(toHostID: UUID(), windowNumber: 20, hostedWindowNumbers: [10, 20], fallbackWindowNumber: nil))
    }

    @Test func presenterGivesEachHostOnlyItsOwnSheets() {
        let presenter = AppSheetPresenter.shared
        let boardHost = UUID()
        let settingsHost = UUID()
        presenter.registerHost(boardHost, windowNumber: 9_001)
        presenter.registerHost(settingsHost, windowNumber: 9_002)
        let sheetID = UUID()
        presenter.present(id: sheetID, onDismiss: {}, hostID: settingsHost) { EmptyView() }
        defer {
            presenter.dismiss(id: sheetID)
            presenter.unregisterHost(boardHost)
            presenter.unregisterHost(settingsHost)
        }

        #expect(presenter.entries(forHostID: settingsHost, windowNumber: 9_002).map(\.id).contains(sheetID))
        #expect(!presenter.entries(forHostID: boardHost, windowNumber: 9_001).map(\.id).contains(sheetID))
    }

    // MARK: - Toasts

    @Test func toastShowsOnlyInItsWindow() {
        #expect(ToastService.isShown(targetWindowNumber: 10, inWindowNumber: 10, hostedWindowNumbers: [10, 20], fallbackWindowNumber: nil))
        #expect(!ToastService.isShown(targetWindowNumber: 10, inWindowNumber: 20, hostedWindowNumbers: [10, 20], fallbackWindowNumber: nil))
        // An untargeted toast shows everywhere.
        #expect(ToastService.isShown(targetWindowNumber: nil, inWindowNumber: 20, hostedWindowNumbers: [10, 20], fallbackWindowNumber: nil))
    }

    @Test func toastWhoseWindowClosedMovesToTheFallback() {
        #expect(ToastService.isShown(targetWindowNumber: 10, inWindowNumber: 20, hostedWindowNumbers: [20, 30], fallbackWindowNumber: 20))
        #expect(!ToastService.isShown(targetWindowNumber: 10, inWindowNumber: 30, hostedWindowNumbers: [20, 30], fallbackWindowNumber: 20))
    }
}
