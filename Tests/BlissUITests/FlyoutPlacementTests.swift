//
//  FlyoutPlacementTests.swift
//  BlissUITests
//
//  A submenu opens beside its row, wherever on the screen the row is.
//

import AppKit
import SwiftUI
import Testing
@testable import BlissUI

@Suite @MainActor struct FlyoutPlacementTests {
    private let screen = NSRect(x: 0, y: 0, width: 1440, height: 900)
    private let size = CGSize(width: 180, height: 136)

    /// Placed with its top 6pt over the row's, as a submenu asks to be.
    private func placed(beside row: NSRect, size: CGSize? = nil) -> NSRect {
        let size = size ?? self.size
        return FlyoutPlacement.frame(NSRect(x: row.maxX, y: row.maxY + 6 - size.height, width: size.width, height: size.height), beside: row, xOffset: 0, screen: screen)
    }

    @Test func opensToTheRightLevelWithItsRow() {
        let row = NSRect(x: 400, y: 500, width: 200, height: 30)
        #expect(placed(beside: row) == NSRect(x: 600, y: 400, width: 180, height: 136))
    }

    @Test func opensToTheLeftWithoutRoomOnTheRight() {
        let row = NSRect(x: 1200, y: 500, width: 200, height: 30)
        #expect(placed(beside: row).maxX == row.minX)
        #expect(FlyoutPlacement.opensOnLeadingSide(of: row, width: 180, xOffset: 0, screen: screen))
    }

    @Test func movesUpAtTheBottomAndStaysBesideItsRow() {
        let row = NSRect(x: 400, y: 20, width: 200, height: 30)
        let frame = placed(beside: row)
        #expect(frame.minY == FloatingMenuMetrics.screenEdgeMargin)
        #expect(frame.minX == row.maxX)
        #expect(frame.maxY > row.maxY)
    }

    @Test func staysOnAScreenTooNarrowForEitherSide() {
        let row = NSRect(x: 100, y: 500, width: 1300, height: 30)
        #expect(placed(beside: row).maxX == screen.maxX)
    }

    @Test func aRowIsAsTallAsTheOffsetExpects() {
        let host = NSHostingView(rootView: QuickActionMenuItem(title: "Copy", icon: "doc") {})
        #expect(host.fittingSize.height + Spacing.menuPadding == MenuRowMetrics.flyoutYOffset)
    }
}
