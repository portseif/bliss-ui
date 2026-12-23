import SwiftUI
import Testing
import BlissUI

/// Compiles only against BlissUI's public API: an infinite canvas with cards, labels, its
/// own background and a zoom control, built the way an app would build it.
@MainActor
@Suite struct CanvasAPITests {
    private struct Card: Identifiable {
        let id: Int
        let rect: CGRect
    }

    private let cards = [Card(id: 1, rect: CGRect(x: 0, y: 0, width: 640, height: 420))]

    @Test func viewportIsValueMathAnAppCanKeep() {
        var viewport = CanvasViewport(offset: CGSize(width: 120, height: 120), scale: 0.26, scaleRange: 0.05...2)
        viewport.pan(by: CGSize(width: 10, height: 0))
        viewport.zoom(by: 1.25, anchoredAt: CGPoint(x: 400, y: 300))
        viewport.zoom(to: 1, anchoredAt: .zero)
        viewport.fit(cards[0].rect, in: CGSize(width: 1_200, height: 800), margin: 80, maximumScale: 2)
        _ = viewport.isVisible(cards[0].rect, in: CGSize(width: 1_200, height: 800), margin: 0)
        _ = viewport.canvasRect(forScreenRect: viewport.screenRect(forCanvasRect: cards[0].rect))
        _ = viewport.canvasPoint(forScreenPoint: viewport.screenPoint(forCanvasPoint: .zero))
        #expect(viewport.scaleRange == 0.05...2)
        #expect(CanvasViewport.defaultScaleRange.contains(1))
        #expect(CanvasViewport.defaultFitMargin > 0)
        #expect(CanvasViewport.defaultVisibilityMargin > 0)
    }

    @Test func infiniteCanvasIsReachable() {
        _ = InfiniteCanvas(viewport: .constant(CanvasViewport())) {
            ForEach(cards) { card in
                Color.white.canvasFrame(card.rect)
                Text(verbatim: "Card").canvasPosition(card.rect.origin, anchor: .bottomLeading)
            }
        }
        _ = InfiniteCanvas(viewport: .constant(CanvasViewport()), isNavigationEnabled: false) {
            Color.white.canvasFrame(cards[0].rect)
        } background: { viewport in
            CanvasDotGrid(viewport: viewport)
                .overlay {
                    Color.clear.contentShape(.rect)
                        .onTapGesture(coordinateSpace: .infiniteCanvas) { location in
                            _ = viewport.canvasPoint(forScreenPoint: location)
                        }
                }
        }
    }

    @Test func zoomControlIsReachable() {
        _ = CanvasZoomControl(viewport: .constant(CanvasViewport()), viewportSize: CGSize(width: 800, height: 600))
        _ = CanvasZoomControl(viewport: .constant(CanvasViewport()), viewportSize: CGSize(width: 800, height: 600),
                              contentBounds: cards[0].rect, showsShortcuts: true)
        _ = CanvasZoomControl(viewport: .constant(CanvasViewport()), viewportSize: CGSize(width: 800, height: 600), topInset: 44,
                              contentBounds: cards[0].rect, showsFitButton: true)
    }
}
