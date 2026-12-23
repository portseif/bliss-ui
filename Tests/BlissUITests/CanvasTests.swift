import CoreGraphics
import Testing
@testable import BlissUI

/// The math behind the infinite canvas: converting between canvas and screen, panning,
/// zooming around a point, fitting content, culling, and where the background dots go.
@MainActor
@Suite struct CanvasTests {
    // MARK: Converting

    @Test func screenAndCanvasPointsRoundTrip() {
        let viewport = CanvasViewport(offset: CGSize(width: 40, height: -20), scale: 0.5)
        let canvasPoint = CGPoint(x: 1_280, y: 900)
        let screenPoint = viewport.screenPoint(forCanvasPoint: canvasPoint)
        #expect(screenPoint == CGPoint(x: 680, y: 430))
        #expect(viewport.canvasPoint(forScreenPoint: screenPoint) == canvasPoint)
    }

    @Test func rectsScaleWithTheZoom() {
        let viewport = CanvasViewport(offset: CGSize(width: 10, height: 10), scale: 0.25)
        let screenRect = viewport.screenRect(forCanvasRect: CGRect(x: 400, y: 800, width: 1_280, height: 900))
        #expect(screenRect == CGRect(x: 110, y: 210, width: 320, height: 225))
        #expect(viewport.canvasRect(forScreenRect: screenRect) == CGRect(x: 400, y: 800, width: 1_280, height: 900))
    }

    // MARK: Moving

    @Test func panMovesTheOrigin() {
        var viewport = CanvasViewport(offset: CGSize(width: 100, height: 100))
        viewport.pan(by: CGSize(width: -30, height: 12))
        #expect(viewport.offset == CGSize(width: 70, height: 112))
    }

    @Test func zoomKeepsTheAnchorStill() {
        var viewport = CanvasViewport(offset: CGSize(width: 100, height: 100), scale: 0.25)
        let anchor = CGPoint(x: 400, y: 300)
        let canvasUnderAnchor = viewport.canvasPoint(forScreenPoint: anchor)
        viewport.zoom(by: 2, anchoredAt: anchor)
        #expect(viewport.scale == 0.5)
        let moved = viewport.screenPoint(forCanvasPoint: canvasUnderAnchor)
        #expect(abs(moved.x - anchor.x) < 0.0001)
        #expect(abs(moved.y - anchor.y) < 0.0001)
    }

    @Test func zoomStaysInsideTheRange() {
        var viewport = CanvasViewport(scale: 1, scaleRange: 0.1...2)
        viewport.zoom(by: 1_000, anchoredAt: .zero)
        #expect(viewport.scale == 2)
        viewport.zoom(to: 0, anchoredAt: .zero)
        #expect(viewport.scale == 0.1)
        #expect(CanvasViewport(scale: 9, scaleRange: 0.1...2).scale == 2)
    }

    // MARK: Fitting

    @Test func fitCentersContentInsideTheMargin() {
        var viewport = CanvasViewport()
        let content = CGRect(x: 1_000, y: 500, width: 2_000, height: 1_000)
        let viewportSize = CGSize(width: 1_240, height: 840)
        viewport.fit(content, in: viewportSize)
        // 1000 of width and 600 of height are left inside the 120 margins; width binds.
        #expect(abs(viewport.scale - 0.5) < 0.0001)
        let screenRect = viewport.screenRect(forCanvasRect: content)
        #expect(abs(screenRect.midX - viewportSize.width / 2) < 0.0001)
        #expect(abs(screenRect.midY - viewportSize.height / 2) < 0.0001)
    }

    @Test func fitStaysBelowWhatCoversTheTop() {
        var viewport = CanvasViewport()
        let content = CGRect(x: 1_000, y: 500, width: 2_000, height: 1_000)
        viewport.fit(content, in: CGSize(width: 2_000, height: 784), topInset: 44)
        // 740 of height is below the bar and 500 of it inside the margins; height binds.
        #expect(abs(viewport.scale - 0.5) < 0.0001)
        let screenRect = viewport.screenRect(forCanvasRect: content)
        #expect(abs(screenRect.midX - 1_000) < 0.0001)
        #expect(abs(screenRect.midY - (44 + 740 / 2)) < 0.0001)
    }

    @Test func fitNeverBlowsUpSmallContent() {
        var viewport = CanvasViewport()
        viewport.fit(CGRect(x: 0, y: 0, width: 100, height: 80), in: CGSize(width: 1_200, height: 800))
        #expect(viewport.scale == 1)
    }

    @Test func fitIgnoresEmptyContent() {
        var viewport = CanvasViewport(offset: CGSize(width: 7, height: 9), scale: 0.3)
        viewport.fit(.zero, in: CGSize(width: 800, height: 600))
        #expect(viewport == CanvasViewport(offset: CGSize(width: 7, height: 9), scale: 0.3))
    }

    // MARK: Visibility

    @Test func visibilityCountsTheMargin() {
        let viewport = CanvasViewport(scale: 0.5)
        let viewportSize = CGSize(width: 1_000, height: 800)
        #expect(viewport.isVisible(CGRect(x: 0, y: 0, width: 400, height: 400), in: viewportSize))
        // Starts 100 points past the right edge on screen: inside the 200-point margin.
        #expect(viewport.isVisible(CGRect(x: 2_200, y: 0, width: 400, height: 400), in: viewportSize))
        #expect(!viewport.isVisible(CGRect(x: 8_000, y: 0, width: 400, height: 400), in: viewportSize))
        #expect(!viewport.isVisible(CGRect(x: 2_200, y: 0, width: 400, height: 400), in: viewportSize, margin: 0))
    }

    // MARK: Dot grid

    @Test func dotsSpreadWithTheZoom() {
        #expect(CanvasDotGridMetrics.screenSpacing(scale: 1) == 24)
        #expect(CanvasDotGridMetrics.screenSpacing(scale: 2) == 48)
        // 24 × 0.26 = 6.24 is too tight, so every other line drops twice: 24.96.
        #expect(abs(CanvasDotGridMetrics.screenSpacing(scale: 0.26) - 24.96) < 0.0001)
        #expect(CanvasDotGridMetrics.screenSpacing(scale: 0) >= CanvasDotGridMetrics.minimumScreenSpacing)
    }

    @Test func firstDotWrapsIntoTheSpacing() {
        #expect(CanvasDotGridMetrics.firstDotPosition(originOnScreen: 130, spacing: 24) == 10)
        #expect(CanvasDotGridMetrics.firstDotPosition(originOnScreen: -30, spacing: 24) == 18)
        #expect(CanvasDotGridMetrics.firstDotPosition(originOnScreen: 0, spacing: 24) == 0)
    }
}
