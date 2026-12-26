//
//  PopupMenuNavigatorTests.swift
//  BlissUITests
//
//  A menu opened with the keys starts on its first row, whatever order the rows
//  and their positions come in, and stays there until a key or the pointer moves.
//

import AppKit
import Testing
@testable import BlissUI

@Suite @MainActor struct PopupMenuNavigatorTests {
    private let rowIDs = (0..<6).map { _ in UUID() }

    private func key(_ code: UInt16) -> NSEvent {
        NSEvent.keyEvent(with: .keyDown, location: .zero, modifierFlags: [], timestamp: 0, windowNumber: 0, context: nil, characters: "", charactersIgnoringModifiers: "", isARepeat: false, keyCode: code)!
    }

    private func register(_ navigator: PopupMenuNavigator, _ ids: [UUID]) {
        for id in ids { navigator.register(id, row: PopupMenuNavigator.Row(activate: {})) }
    }

    /// The rows sit in `rowIDs`' order, and say so in the order of `ids`.
    private func place(_ navigator: PopupMenuNavigator, _ ids: [UUID]) {
        for id in ids { navigator.updatePosition(id, minY: CGFloat(rowIDs.firstIndex(of: id)! * 32)) }
    }

    @Test func theFirstRowWaitsForThePositions() {
        let navigator = PopupMenuNavigator()
        navigator.focusFirstRowWhenReady()
        register(navigator, rowIDs)
        #expect(navigator.focusedRowID == nil)
        place(navigator, rowIDs.reversed())
        #expect(navigator.focusedRowID == rowIDs[0])
        _ = navigator.handle(key(125))
        #expect(navigator.focusedRowID == rowIDs[1])
    }

    @Test func aPositionCanComeBeforeItsRow() {
        let navigator = PopupMenuNavigator()
        navigator.focusFirstRowWhenReady()
        place(navigator, rowIDs.reversed())
        register(navigator, rowIDs.shuffled())
        #expect(navigator.focusedRowID == rowIDs[0])
    }

    @Test func rowsThatMoveLeaveTheHighlightWhereAKeyPutIt() {
        let navigator = PopupMenuNavigator()
        register(navigator, rowIDs)
        place(navigator, rowIDs)
        navigator.focusFirstRowWhenReady()
        _ = navigator.handle(key(125))
        place(navigator, rowIDs.reversed())
        #expect(navigator.focusedRowID == rowIDs[1])
    }

    @Test func rowsThatMoveLeaveTheHighlightWhereThePointerPutIt() {
        let navigator = PopupMenuNavigator()
        register(navigator, rowIDs)
        place(navigator, rowIDs)
        navigator.focusFirstRowWhenReady()
        navigator.notePointerHover(rowIDs[3])
        place(navigator, rowIDs.reversed())
        #expect(navigator.focusedRowID == rowIDs[3])
    }

    /// A submenu that's opened again has new rows while the old ones go.
    @Test func newRowsTakeOverFromTheOldOnes() {
        let navigator = PopupMenuNavigator()
        let oldRows = [UUID(), UUID()]
        register(navigator, oldRows)
        for (index, id) in oldRows.enumerated() { navigator.updatePosition(id, minY: CGFloat(index * 32)) }
        navigator.focusFirstRowWhenReady()
        register(navigator, rowIDs)
        for id in oldRows { navigator.unregister(id) }
        place(navigator, rowIDs)
        #expect(navigator.focusedRowID == rowIDs[0])
    }
}
