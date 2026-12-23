//
//  CanvasZoomControl.swift
//  BlissUI
//

import SwiftUI

/// "− 26% +" for an `InfiniteCanvas`: zoom out, the zoom level, zoom in. Clicking the
/// level opens Zoom to fit, 50% and 100%. The buttons zoom around the middle of the view.
/// `showsFitButton` puts Zoom to fit on the card too, one click away.
///
/// It floats over the canvas on a panel card, usually in the bottom-leading corner:
///
///     .overlay(alignment: .bottomLeading) {
///         CanvasZoomControl(viewport: $viewport, viewportSize: size, contentBounds: bounds)
///             .padding(Spacing.md)
///     }
public struct CanvasZoomControl: View {
    @Binding private var viewport: CanvasViewport
    private let viewportSize: CGSize
    private let topInset: CGFloat
    private let contentBounds: CGRect?
    private let showsFitButton: Bool
    private let showsShortcuts: Bool

    @State private var isMenuPresented = false

    /// - Parameters:
    ///   - viewport: The canvas's viewport.
    ///   - viewportSize: The canvas view's size, to zoom around its middle and fit content into it.
    ///   - topInset: How much of the view's top something covers, such as a title bar the canvas
    ///     runs under. Zooming and fitting go by what's below it.
    ///   - contentBounds: The canvas rect Zoom to fit shows; nil leaves Zoom to fit out.
    ///   - showsFitButton: Adds a Zoom to fit button after the +, as well as in the menu.
    ///   - showsShortcuts: Shows ⌘= ⌘- ⌘0 ⌘1 in the tooltips and menu. Turn it on only
    ///     when the app binds those keys to the same actions (menu commands, say).
    public init(
        viewport: Binding<CanvasViewport>,
        viewportSize: CGSize,
        topInset: CGFloat = 0,
        contentBounds: CGRect? = nil,
        showsFitButton: Bool = false,
        showsShortcuts: Bool = false
    ) {
        self._viewport = viewport
        self.viewportSize = viewportSize
        self.topInset = topInset
        self.contentBounds = contentBounds
        self.showsFitButton = showsFitButton
        self.showsShortcuts = showsShortcuts
    }

    private var percent: Int { Int((viewport.scale * 100).rounded()) }
    private var center: CGPoint { CGPoint(x: viewportSize.width / 2, y: (topInset + viewportSize.height) / 2) }

    public var body: some View {
        HStack(spacing: Spacing.hairline) {
            zoomButton(String(localized: "Zoom out", bundle: .module), symbol: "minus", shortcut: "⌘-",
                       factor: CanvasZoomMetrics.stepOutFactor)
            Button {
                isMenuPresented.toggle()
            } label: {
                SlidingNumber(value: percent, font: Typography.labelMedium, suffix: "%")
                    .frame(minWidth: Sizing.controlLarge)
            }
            .buttonStyle(FocusablePlainButtonStyle())
            .accessibilityLabel(Text("Zoom level", bundle: .module))
            .accessibilityValue(Text(Double(viewport.scale), format: .percent.precision(.fractionLength(0))))
            .floatingMenu(isPresented: $isMenuPresented, xPosition: .leading, yPosition: .above) {
                CanvasZoomMenu(isPresented: $isMenuPresented, viewport: $viewport, viewportSize: viewportSize, topInset: topInset,
                               contentBounds: contentBounds, showsShortcuts: showsShortcuts)
            }
            zoomButton(String(localized: "Zoom in", bundle: .module), symbol: "plus", shortcut: "⌘=",
                       factor: CanvasZoomMetrics.stepInFactor)
            if showsFitButton, let contentBounds {
                Divider()
                    .frame(height: Sizing.iconDefault)
                let title = String(localized: "Zoom to fit", bundle: .module)
                Button {
                    viewport.fit(contentBounds, in: viewportSize, topInset: topInset)
                } label: {
                    BlissSymbol(CanvasZoomMetrics.fitSymbol)
                }
                .buttonStyle(ToolbarIconButtonStyle(compact: true))
                .accessibilityLabel(Text(verbatim: title))
                .modifier(CanvasZoomTooltip(title: title, shortcut: showsShortcuts ? "⌘0" : nil))
            }
        }
        // The buttons pad their own sides by `insetSpacing`, so the card adds it only
        // above and below: the same gap on every edge.
        .padding(.vertical, Spacing.insetSpacing)
        .background(Color.controlBackground, in: .rect(cornerRadius: Sizing.radiusLarge))
        .overlay { RoundedRectangle(cornerRadius: Sizing.radiusLarge).strokeBorder(Color.menuBorder, lineWidth: 1) }
        .elevation(.panel)
    }

    private func zoomButton(_ title: String, symbol: String, shortcut: String, factor: CGFloat) -> some View {
        Button {
            viewport.zoom(by: factor, anchoredAt: center)
        } label: {
            BlissSymbol(symbol)
        }
        .buttonStyle(ToolbarIconButtonStyle(compact: true))
        .disabled(factor < 1 ? viewport.scale <= viewport.scaleRange.lowerBound : viewport.scale >= viewport.scaleRange.upperBound)
        .accessibilityLabel(Text(verbatim: title))
        .modifier(CanvasZoomTooltip(title: title, shortcut: showsShortcuts ? shortcut : nil))
    }
}

/// Zoom to fit, 50% and 100%. A view struct with bindings, as a floating menu's content must be.
struct CanvasZoomMenu: View {
    @Binding var isPresented: Bool
    @Binding var viewport: CanvasViewport
    let viewportSize: CGSize
    var topInset: CGFloat = 0
    let contentBounds: CGRect?
    let showsShortcuts: Bool

    private var center: CGPoint { CGPoint(x: viewportSize.width / 2, y: (topInset + viewportSize.height) / 2) }

    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            if let contentBounds {
                QuickActionMenuItem(title: .verbatim(String(localized: "Zoom to fit", bundle: .module)),
                                    icon: CanvasZoomMetrics.fitSymbol, shortcut: showsShortcuts ? "⌘0" : nil) {
                    viewport.fit(contentBounds, in: viewportSize, topInset: topInset)
                    isPresented = false
                }
            }
            ForEach(CanvasZoomMetrics.presetScales, id: \.self) { presetScale in
                QuickActionMenuItem(title: .verbatim(Double(presetScale).formatted(.percent.precision(.fractionLength(0)))),
                                    icon: presetScale < 1 ? "minus.magnifyingglass" : "1.magnifyingglass",
                                    shortcut: showsShortcuts && presetScale == 1 ? "⌘1" : nil,
                                    isChecked: abs(viewport.scale - presetScale) < 0.005) {
                    viewport.zoom(to: presetScale, anchoredAt: center)
                    isPresented = false
                }
            }
        }
        .padding(Spacing.menuPadding)
        .frame(minWidth: Sizing.menuMinWidth)
    }
}

/// The button's tooltip, with its key cap when the app binds the shortcut.
private struct CanvasZoomTooltip: ViewModifier {
    let title: String
    let shortcut: String?

    func body(content: Content) -> some View {
        if let shortcut {
            content.tooltip(.verbatim(title), shortcut: shortcut)
        } else {
            content.tooltip(.verbatim(title))
        }
    }
}

enum CanvasZoomMetrics {
    /// One click of − or +: four clicks in, five out, land back near where they started.
    static let stepOutFactor: CGFloat = 0.8
    static let stepInFactor: CGFloat = 1.25
    /// The fixed zooms in the menu.
    static let presetScales: [CGFloat] = [0.5, 1]
    static let fitSymbol = "arrow.up.left.and.arrow.down.right"
}

private struct CanvasZoomControlPreview: View {
    @State private var viewport = CanvasViewport(scale: 0.26)

    var body: some View {
        CanvasZoomControl(viewport: $viewport, viewportSize: CGSize(width: 800, height: 600),
                          contentBounds: CGRect(x: 0, y: 0, width: 2400, height: 1600), showsFitButton: true, showsShortcuts: true)
            .padding(Spacing.lg)
    }
}

#Preview("Zoom control", traits: .fixedLayout(width: 220, height: 90)) {
    CanvasZoomControlPreview()
        .background(Color.contentAreaBackground)
        .blissTheme()
}
