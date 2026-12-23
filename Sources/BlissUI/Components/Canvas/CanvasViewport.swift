//
//  CanvasViewport.swift
//  BlissUI
//
//  Where an infinite canvas is looking. Pure math on value types, so an app can
//  persist it, test it, and drive it from its own controls.
//

import CoreGraphics

/// Where an `InfiniteCanvas` is looking: how far it's panned and how far it's zoomed.
///
/// Content lives in canvas coordinates (a card at `x: 1400`); screen coordinates are
/// points inside the canvas view, from its top-leading corner. `offset` is where the
/// canvas origin sits on screen and `scale` is screen points per canvas unit, so a
/// canvas point lands at `point * scale + offset`.
public nonisolated struct CanvasViewport: Equatable, Sendable {
    /// How far a canvas zooms out and in unless you say otherwise: 5% to 400%.
    public static let defaultScaleRange: ClosedRange<CGFloat> = 0.05...4
    /// The room `fit(_:in:)` leaves around content, in screen points.
    public static let defaultFitMargin: CGFloat = 120
    /// How far past the edges `isVisible(_:in:)` still counts content as on screen, so
    /// it's built before it scrolls into view rather than popping in.
    public static let defaultVisibilityMargin: CGFloat = 200

    /// Where the canvas origin sits on screen.
    public var offset: CGSize
    /// Screen points per canvas unit: 1 is 100%.
    public var scale: CGFloat
    /// The zoom stays inside this range however it's changed.
    public var scaleRange: ClosedRange<CGFloat>

    public init(offset: CGSize = .zero, scale: CGFloat = 1, scaleRange: ClosedRange<CGFloat> = CanvasViewport.defaultScaleRange) {
        self.offset = offset
        self.scaleRange = scaleRange
        self.scale = min(max(scale, scaleRange.lowerBound), scaleRange.upperBound)
    }

    // MARK: - Converting

    public func screenPoint(forCanvasPoint canvasPoint: CGPoint) -> CGPoint {
        CGPoint(x: canvasPoint.x * scale + offset.width, y: canvasPoint.y * scale + offset.height)
    }

    public func canvasPoint(forScreenPoint screenPoint: CGPoint) -> CGPoint {
        CGPoint(x: (screenPoint.x - offset.width) / scale, y: (screenPoint.y - offset.height) / scale)
    }

    public func screenRect(forCanvasRect canvasRect: CGRect) -> CGRect {
        CGRect(origin: screenPoint(forCanvasPoint: canvasRect.origin),
               size: CGSize(width: canvasRect.width * scale, height: canvasRect.height * scale))
    }

    public func canvasRect(forScreenRect screenRect: CGRect) -> CGRect {
        CGRect(origin: canvasPoint(forScreenPoint: screenRect.origin),
               size: CGSize(width: screenRect.width / scale, height: screenRect.height / scale))
    }

    // MARK: - Moving

    /// Moves the canvas with the pointer: a drag or scroll of `screenDelta` points.
    public mutating func pan(by screenDelta: CGSize) {
        offset.width += screenDelta.width
        offset.height += screenDelta.height
    }

    /// Multiplies the zoom by `zoomFactor` (2 doubles it), keeping the canvas point under
    /// `screenAnchor` where it is on screen: under the pointer for a pinch, at the
    /// middle of the view for a button.
    public mutating func zoom(by zoomFactor: CGFloat, anchoredAt screenAnchor: CGPoint) {
        zoom(to: scale * zoomFactor, anchoredAt: screenAnchor)
    }

    /// Sets the zoom (1 is 100%), keeping the canvas point under `screenAnchor` in place.
    public mutating func zoom(to newScale: CGFloat, anchoredAt screenAnchor: CGPoint) {
        let canvasAnchor = canvasPoint(forScreenPoint: screenAnchor)
        scale = min(max(newScale, scaleRange.lowerBound), scaleRange.upperBound)
        offset = CGSize(width: screenAnchor.x - canvasAnchor.x * scale, height: screenAnchor.y - canvasAnchor.y * scale)
    }

    /// Centers `canvasRect` in a view of `viewportSize` and zooms until it fills the view
    /// less `margin` on every side, never past `maximumScale` (100% by default, so a
    /// single small card isn't blown up). Does nothing for an empty rect or view.
    ///
    /// `topInset` is how much of the view's top something covers, such as a title bar the
    /// canvas runs under: the rect fits in what's below it.
    public mutating func fit(
        _ canvasRect: CGRect,
        in viewportSize: CGSize,
        topInset: CGFloat = 0,
        margin: CGFloat = CanvasViewport.defaultFitMargin,
        maximumScale: CGFloat = 1
    ) {
        let visibleHeight = viewportSize.height - topInset
        guard canvasRect.width > 0, canvasRect.height > 0, viewportSize.width > 0, visibleHeight > 0 else { return }
        // A view smaller than its margins still gets a sliver to fit into.
        let availableWidth = max(viewportSize.width - margin * 2, viewportSize.width / 4)
        let availableHeight = max(visibleHeight - margin * 2, visibleHeight / 4)
        let fittedScale = min(availableWidth / canvasRect.width, availableHeight / canvasRect.height, maximumScale)
        scale = min(max(fittedScale, scaleRange.lowerBound), scaleRange.upperBound)
        offset = CGSize(width: (viewportSize.width - canvasRect.width * scale) / 2 - canvasRect.minX * scale,
                        height: topInset + (visibleHeight - canvasRect.height * scale) / 2 - canvasRect.minY * scale)
    }

    // MARK: - Visibility

    /// Whether `canvasRect` is on screen in a view of `viewportSize`, or within `margin`
    /// points of it. Filter content with it so only what's near the view is built.
    public func isVisible(
        _ canvasRect: CGRect,
        in viewportSize: CGSize,
        margin: CGFloat = CanvasViewport.defaultVisibilityMargin
    ) -> Bool {
        let viewport = CGRect(origin: .zero, size: viewportSize).insetBy(dx: -margin, dy: -margin)
        return screenRect(forCanvasRect: canvasRect).intersects(viewport)
    }
}
