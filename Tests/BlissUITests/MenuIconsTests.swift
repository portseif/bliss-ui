//
//  MenuIconsTests.swift
//  BlissUITests
//
//  `showIcons: false` takes the icon and its slot out of a row, for one row or
//  for every row of a menu.
//

import AppKit
import SwiftUI
import Testing
@testable import BlissUI

@Suite @MainActor struct MenuIconsTests {
    private let slot = MenuRowMetrics.iconSlot + MenuRowMetrics.iconSpacing

    private func size<V: View>(_ view: V) -> CGSize {
        NSHostingView(rootView: view.fixedSize()).fittingSize
    }

    @Test func aRowWithoutItsIconKeepsItsHeight() {
        let with = size(QuickActionMenuItem(title: "Rename", icon: "pencil", shortcut: "⌘R") {})
        let without = size(QuickActionMenuItem(title: "Rename", icon: "pencil", shortcut: "⌘R", showIcons: false) {})
        #expect(with.width - without.width == slot)
        #expect(with.height == without.height)
    }

    @Test func aFlyoutRowWithoutItsIconKeepsItsHeight() {
        func row(_ showIcons: Bool) -> some View {
            QuickActionFlyoutRow(title: "Open in", icon: "folder", showIcons: showIcons, isPresented: .constant(false), onHoverEnter: {}) { EmptyView() }
        }
        #expect(size(row(true)).width - size(row(false)).width == slot)
        #expect(size(row(true)).height == size(row(false)).height)
    }

    @Test func aMenuTurnsThemOffForAllItsRows() {
        let row = QuickActionMenuItem(title: "Rename", icon: "pencil") {}
        #expect(size(row).width - size(row.environment(\.showsMenuIcons, false)).width == slot)
    }
}
