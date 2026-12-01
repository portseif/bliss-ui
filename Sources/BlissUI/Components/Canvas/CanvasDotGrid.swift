//
//  CanvasDotGrid.swift
//  BlissUI
//

import SwiftUI

/// The dots behind an `InfiniteCanvas`. They sit on a fixed canvas grid, so they pan and
/// zoom with the content; zoomed far out, every other line drops until the dots are
/// comfortably apart again, so the grid never turns to noise. All the dots are one path,
/// so a pan redraws a single fill.
public struct CanvasDotGrid: View {
    private let viewport: CanvasViewport

    public init(viewport: CanvasViewport) {
        self.viewport = viewport
    }

    public var body: some View {
        Canvas { context, size in
            let spacing = CanvasDotGridMetrics.screenSpacing(scale: viewport.scale)
            let origin = viewport.screenPoint(forCanvasPoint: .zero)
            let radius = CanvasDotGridMetrics.dotDiameter / 2
            var dots = Path()
            var y = CanvasDotGridMetrics.firstDotPosition(originOnScreen: origin.y, spacing: spacing)
            while y <= size.height {
                var x = CanvasDotGridMetrics.firstDotPosition(originOnScreen: origin.x, spacing: spacing)
                while x <= size.width {
                    dots.addEllipse(in: CGRect(x: x - radius, y: y - radius,
                                               width: CanvasDotGridMetrics.dotDiameter, height: CanvasDotGridMetrics.dotDiameter))
                    x += spacing
                }
                y += spacing
            }
            context.fill(dots, with: .color(Color.textTertiary.opacity(CanvasDotGridMetrics.dotOpacity)))
        }
        .allowsHitTesting(false)
        .accessibilityHidden(true)
    }
}

/// Where the dots fall on screen.
enum CanvasDotGridMetrics {
    /// Canvas units between dots at full density.
    static let canvasSpacing: CGFloat = 24
    /// The closest dots get on screen before every other line drops.
    static let minimumScreenSpacing: CGFloat = 14
    static let dotDiameter: CGFloat = 2
    static let dotOpacity: Double = 0.6

    /// Screen points between neighboring dots at this zoom.
    static func screenSpacing(scale: CGFloat) -> CGFloat {
        // A zero or negative scale would never reach the minimum.
        var spacing = canvasSpacing * max(scale, CanvasViewport.defaultScaleRange.lowerBound)
        while spacing < minimumScreenSpacing { spacing *= 2 }
        return spacing
    }

    /// The first dot's screen position along one axis: the canvas origin wrapped into
    /// `0 ..< spacing`, so drawing can start at the view's leading edge.
    static func firstDotPosition(originOnScreen: CGFloat, spacing: CGFloat) -> CGFloat {
        let remainder = originOnScreen.truncatingRemainder(dividingBy: spacing)
        return remainder < 0 ? remainder + spacing : remainder
    }
}

#Preview("Dot grid", traits: .fixedLayout(width: 480, height: 320)) {
    CanvasDotGrid(viewport: CanvasViewport(offset: CGSize(width: 40, height: 30), scale: 0.5))
        .background(Color.contentAreaBackground)
        .blissTheme()
}
