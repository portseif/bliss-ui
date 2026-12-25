//
//  WindowAccessor.swift
//  BlissUI
//
//  Reaches the hosting NSWindow from SwiftUI to configure it.
//

import AppKit
import SwiftUI

/// A view that provides access to the underlying NSWindow for configuration
struct WindowAccessor: NSViewRepresentable {
    let configure: (NSWindow) -> Void

    func makeNSView(context: Context) -> AccessorView {
        AccessorView(configure: configure)
    }

    func updateNSView(_ nsView: AccessorView, context: Context) {
        nsView.configure = configure
        nsView.configureSoon()
    }

    /// Waits to join its window. Looking a turn of the main queue after the view
    /// was made can be too soon, and nothing made it look again.
    final class AccessorView: NSView {
        var configure: (NSWindow) -> Void

        init(configure: @escaping (NSWindow) -> Void) {
            self.configure = configure
            super.init(frame: .zero)
        }

        @available(*, unavailable)
        required init?(coder: NSCoder) { fatalError("init(coder:) has not been implemented") }

        override func viewDidMoveToWindow() {
            super.viewDidMoveToWindow()
            if window != nil { configureSoon() }
        }

        /// Once SwiftUI's update is over: `configure` may set state.
        func configureSoon() {
            DispatchQueue.main.async {
                if let window = self.window { self.configure(window) }
            }
        }
    }
}

extension View {
    /// Runs `configure` with the hosting window once it's attached, and again
    /// on updates. Keep it idempotent.
    public func onWindow(_ configure: @escaping (NSWindow) -> Void) -> some View {
        background { WindowAccessor(configure: configure) }
    }
}
