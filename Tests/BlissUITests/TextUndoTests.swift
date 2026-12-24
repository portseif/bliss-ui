import AppKit
import SwiftUI
import Testing
@testable import BlissUI

/// Typing is undone in the text view it was typed in. On the window's own undo
/// stack it would outlive the view, and a later undo there would crash.
@MainActor
struct TextUndoTests {
    private func textView(in view: NSView?) -> NSTextView? {
        guard let view else { return nil }
        return view as? NSTextView ?? view.subviews.lazy.compactMap { textView(in: $0) }.first
    }

    private func window(showing content: some View) throws -> (window: NSWindow, textView: NSTextView) {
        let window = NSWindow(contentRect: NSRect(x: 0, y: 0, width: 300, height: 200), styleMask: [.titled], backing: .buffered, defer: true)
        window.isReleasedWhenClosed = false
        window.contentView = NSHostingView(rootView: content)
        window.contentView?.layoutSubtreeIfNeeded()
        return (window, try #require(textView(in: window.contentView)))
    }

    private func checkTypingStaysOffTheWindowsStack(_ content: some View) throws {
        let (window, textView) = try window(showing: content)
        textView.insertText("Hello", replacementRange: NSRange(location: 0, length: 0))
        #expect(textView.undoManager?.canUndo == true)
        #expect(window.undoManager?.canUndo == false)
        textView.undoManager?.undo()
        #expect(textView.string.isEmpty)
        window.contentView = nil
    }

    @Test func aTextAreaKeepsItsOwnUndo() throws {
        try checkTypingStaysOffTheWindowsStack(TextArea("Notes", text: .constant("")))
    }

    @Test func aRichTextEditorKeepsItsOwnUndo() throws {
        try checkTypingStaysOffTheWindowsStack(RichTextEditor("Notes", text: .constant(AttributedString())))
    }
}
