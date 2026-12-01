//
//  InfiniteCanvas.swift
//  BlissUI
//
//  A board that pans and zooms without end. The canvas owns navigation (scroll,
//  pinch, ⌘-scroll) and placement; the app owns the viewport and every gesture on
//  its content.
//

import AppKit
import SwiftUI

/// A board that pans and zooms without end, like a design tool's canvas.
///
/// Two-finger scroll (or a mouse wheel) pans, and pinch or ⌘/⌃-scroll zooms around the
/// pointer. Content is laid out in canvas coordinates: `.canvasFrame(_:)` gives a child
/// a canvas rect it fills at the current zoom, and `.canvasPosition(_:anchor:)` pins a
/// child to a canvas point at its own size (a note or a pin that stays readable at any
/// zoom).
///
///     InfiniteCanvas(viewport: $viewport) {
///         ForEach(cards) { card in
///             CardView(card).canvasFrame(card.rect)
///         }
///     }
///     .overlay(alignment: .bottomLeading) {
///         CanvasZoomControl(viewport: $viewport, viewportSize: size).padding(Spacing.md)
///     }
///
/// The viewport is the caller's to keep, persist and change, and gestures on content are
/// the caller's too, in the `.infiniteCanvas` coordinate space. Empty canvas shows a
/// `CanvasDotGrid`; pass `background:` to replace it, which is also where a click or a
/// drag on empty canvas (deselect, marquee select) belongs. Filter big boards with
/// `CanvasViewport.isVisible(_:in:)` so only what's near the view is built.
public struct InfiniteCanvas<Content: View, Background: View>: View {
    @Binding private var viewport: CanvasViewport
    private let isNavigationEnabled: Bool
    private let content: Content
    private let background: (CanvasViewport) -> Background

    @State private var canvasSize: CGSize = .zero

    /// - Parameters:
    ///   - viewport: Where the canvas is looking. Scrolling and pinching change it.
    ///   - isNavigationEnabled: Off while something floats over the canvas that should
    ///     take its own scrolling instead (a panel, a modal).
    ///   - content: Children placed with `.canvasFrame(_:)` or `.canvasPosition(_:anchor:)`.
    ///   - background: Drawn behind the content on `Color.contentAreaBackground`, given
    ///     the current viewport.
    public init(
        viewport: Binding<CanvasViewport>,
        isNavigationEnabled: Bool = true,
        @ViewBuilder content: () -> Content,
        @ViewBuilder background: @escaping (CanvasViewport) -> Background
    ) {
        self._viewport = viewport
        self.isNavigationEnabled = isNavigationEnabled
        self.content = content()
        self.background = background
    }

    public var body: some View {
        ZStack(alignment: .topLeading) {
            Color.contentAreaBackground
            background(viewport)
            CanvasContentLayout(viewport: viewport) {
                content
            }
        }
        .clipped()
        .coordinateSpace(.infiniteCanvas)
        .onGeometryChange(for: CGSize.self) { $0.size } action: { canvasSize = $0 }
        .background(alignment: .topLeading) {
            // A zero-size view at the canvas's top-leading corner, told the canvas's size.
            // Spread over the canvas, an AppKit view would sit above all of SwiftUI's
            // content and reset a `.pointerStyle` set on it (a hand for panning) to the
            // arrow as soon as the pointer moved.
            CanvasNavigationMonitor(
                isEnabled: isNavigationEnabled,
                canvasSize: canvasSize,
                onPan: { delta in viewport.pan(by: delta) },
                onZoom: { factor, anchor in viewport.zoom(by: factor, anchoredAt: anchor) }
            )
            .frame(width: 0, height: 0)
        }
    }
}

extension InfiniteCanvas where Background == CanvasDotGrid {
    /// A canvas on the dot grid.
    public init(
        viewport: Binding<CanvasViewport>,
        isNavigationEnabled: Bool = true,
        @ViewBuilder content: () -> Content
    ) {
        self.init(viewport: viewport, isNavigationEnabled: isNavigationEnabled, content: content) { viewport in
            CanvasDotGrid(viewport: viewport)
        }
    }
}

extension CoordinateSpaceProtocol where Self == NamedCoordinateSpace {
    /// The nearest `InfiniteCanvas`'s view: screen points from its top-leading corner, the
    /// space `CanvasViewport` converts to and from.
    public static var infiniteCanvas: NamedCoordinateSpace { .named("BlissUI.InfiniteCanvas") }
}

// MARK: - Placement

extension View {
    /// Lays this view out over `canvasRect` inside an `InfiniteCanvas`: it's offered the
    /// rect's size at the current zoom and moves and scales with the canvas.
    public func canvasFrame(_ canvasRect: CGRect) -> some View {
        layoutValue(key: CanvasPlacementKey.self, value: .frame(canvasRect))
    }

    /// Pins this view's `anchor` to `canvasPoint` inside an `InfiniteCanvas`, at the size
    /// it wants: it moves with the canvas but doesn't scale (a note, a pin, a label above
    /// a card with `anchor: .bottomLeading`).
    public func canvasPosition(_ canvasPoint: CGPoint, anchor: UnitPoint = .topLeading) -> some View {
        layoutValue(key: CanvasPlacementKey.self, value: .position(canvasPoint, anchor: anchor))
    }
}

/// Where a child of the canvas goes.
nonisolated enum CanvasPlacement: Equatable {
    case frame(CGRect)
    case position(CGPoint, anchor: UnitPoint)
}

nonisolated struct CanvasPlacementKey: LayoutValueKey {
    /// A child with no placement sits at the canvas origin.
    static let defaultValue = CanvasPlacement.position(.zero, anchor: .topLeading)
}

/// Places each child from its canvas placement, so hit testing, accessibility frames and
/// popover anchors match what's on screen.
struct CanvasContentLayout: Layout {
    var viewport: CanvasViewport

    func sizeThatFits(proposal: ProposedViewSize, subviews: Subviews, cache: inout ()) -> CGSize {
        proposal.replacingUnspecifiedDimensions()
    }

    func placeSubviews(in bounds: CGRect, proposal: ProposedViewSize, subviews: Subviews, cache: inout ()) {
        for subview in subviews {
            switch subview[CanvasPlacementKey.self] {
            case .frame(let canvasRect):
                let screenRect = viewport.screenRect(forCanvasRect: canvasRect)
                subview.place(at: CGPoint(x: bounds.minX + screenRect.minX, y: bounds.minY + screenRect.minY),
                              anchor: .topLeading, proposal: ProposedViewSize(screenRect.size))
            case .position(let canvasPoint, let anchor):
                let screenPoint = viewport.screenPoint(forCanvasPoint: canvasPoint)
                subview.place(at: CGPoint(x: bounds.minX + screenPoint.x, y: bounds.minY + screenPoint.y),
                              anchor: anchor, proposal: .unspecified)
            }
        }
    }
}

// MARK: - Navigation

/// Pans on two-finger scroll and zooms on ⌘/⌃-scroll and pinch. SwiftUI has no
/// scroll-wheel gesture for a free canvas, so this watches the window's events while
/// they land inside the canvas, and goes away with the view. It never takes clicks,
/// and it's a zero-size view at the canvas's top-leading corner that's told the
/// canvas's size, so it never covers the canvas either.
struct CanvasNavigationMonitor: NSViewRepresentable {
    var isEnabled: Bool
    var canvasSize: CGSize
    var onPan: (CGSize) -> Void
    var onZoom: (CGFloat, CGPoint) -> Void

    func makeNSView(context: Context) -> MonitorView {
        let view = MonitorView()
        update(view)
        return view
    }

    func updateNSView(_ view: MonitorView, context: Context) {
        update(view)
    }

    static func dismantleNSView(_ view: MonitorView, coordinator: ()) {
        view.removeMonitor()
    }

    private func update(_ view: MonitorView) {
        view.isEnabled = isEnabled
        view.canvasSize = canvasSize
        view.onPan = onPan
        view.onZoom = onZoom
    }

    final class MonitorView: NSView {
        var isEnabled = true
        /// The canvas this view sits at the top-leading corner of.
        var canvasSize: CGSize = .zero
        var onPan: (CGSize) -> Void = { _ in }
        var onZoom: (CGFloat, CGPoint) -> Void = { _, _ in }
        private var monitor: Any?

        override var isFlipped: Bool { true }

        /// Only observes scroll and pinch events.
        override func hitTest(_ point: NSPoint) -> NSView? { nil }

        override func viewDidMoveToWindow() {
            super.viewDidMoveToWindow()
            removeMonitor()
            guard window != nil else { return }
            monitor = NSEvent.addLocalMonitorForEvents(matching: [.scrollWheel, .magnify]) { [weak self] event in
                guard let self else { return event }
                return handle(event)
            }
        }

        func removeMonitor() {
            if let monitor { NSEvent.removeMonitor(monitor) }
            monitor = nil
        }

        private func handle(_ event: NSEvent) -> NSEvent? {
            guard isEnabled, let window, event.window === window else { return event }
            // Flipped, and at the canvas's corner: this is the point in canvas view space.
            let location = convert(event.locationInWindow, from: nil)
            guard CGRect(origin: .zero, size: canvasSize).contains(location) else { return event }

            switch event.type {
            case .scrollWheel:
                if event.modifierFlags.contains(.command) || event.modifierFlags.contains(.control) {
                    // A wheel's line steps are coarse next to a trackpad's points.
                    let delta = event.hasPreciseScrollingDeltas ? event.scrollingDeltaY : event.scrollingDeltaY * CanvasNavigationMetrics.wheelZoomStep
                    onZoom(exp(delta * CanvasNavigationMetrics.scrollZoomSensitivity), location)
                } else {
                    let multiplier = event.hasPreciseScrollingDeltas ? 1 : CanvasNavigationMetrics.wheelPanStep
                    onPan(CGSize(width: event.scrollingDeltaX * multiplier, height: event.scrollingDeltaY * multiplier))
                }
                return nil
            case .magnify:
                onZoom(1 + event.magnification, location)
                return nil
            default:
                return event
            }
        }
    }
}

enum CanvasNavigationMetrics {
    /// Zoom per point of ⌘-scroll: `exp(delta × this)`, so equal scrolls give equal steps.
    static let scrollZoomSensitivity: CGFloat = 0.01
    /// A mouse wheel's line counts as this many points when it zooms…
    static let wheelZoomStep: CGFloat = 8
    /// …and as this many when it pans.
    static let wheelPanStep: CGFloat = 12
}

// MARK: - Preview

private struct InfiniteCanvasPreview: View {
    private struct Card: Identifiable {
        let id: Int
        let title: String
        let rect: CGRect
    }

    private let cards = [
        Card(id: 1, title: "Home", rect: CGRect(x: 0, y: 0, width: 640, height: 420)),
        Card(id: 2, title: "Pricing", rect: CGRect(x: 760, y: 0, width: 640, height: 420)),
        Card(id: 3, title: "Checkout", rect: CGRect(x: 0, y: 540, width: 640, height: 420)),
    ]
    @State private var viewport = CanvasViewport(offset: CGSize(width: 60, height: 60), scale: 0.4)
    @State private var viewportSize = CGSize.zero

    var body: some View {
        InfiniteCanvas(viewport: $viewport) {
            ForEach(cards) { card in
                RoundedRectangle(cornerRadius: Sizing.radiusLarge)
                    .fill(Color.controlBackground)
                    .overlay { RoundedRectangle(cornerRadius: Sizing.radiusLarge).strokeBorder(Color.menuBorder, lineWidth: 1) }
                    .canvasFrame(card.rect)
                Text(verbatim: card.title)
                    .font(Typography.captionSmall)
                    .foregroundStyle(.secondary)
                    .padding(.bottom, Spacing.xxs)
                    .canvasPosition(card.rect.origin, anchor: .bottomLeading)
            }
        }
        .onGeometryChange(for: CGSize.self) { $0.size } action: { viewportSize = $0 }
        .overlay(alignment: .bottomLeading) {
            CanvasZoomControl(viewport: $viewport, viewportSize: viewportSize,
                              contentBounds: cards.map(\.rect).reduce(cards[0].rect) { $0.union($1) })
                .padding(Spacing.md)
        }
    }
}

#Preview("Infinite canvas", traits: .fixedLayout(width: 640, height: 420)) {
    InfiniteCanvasPreview()
        .blissTheme()
}
