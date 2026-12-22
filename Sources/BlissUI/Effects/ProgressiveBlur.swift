//
//  ProgressiveBlur.swift
//  BlissUI
//
//  The blur behind a `WindowTitleBar(background: .progressiveBlur)`: none at
//  its bottom edge, full at its top, and no tint.
//

import AppKit
import SwiftUI

/// A blur that grows from nothing at its bottom edge to `radius` at its top,
/// over whatever the window draws behind it, with no tint: content dissolves
/// into the window's edge instead of being cut off or washed over.
///
/// SwiftUI has no variable blur. A `Material` is one radius with a tint, and
/// the soft scroll edge effect (`scrollEdgeEffectStyle(.soft, for:)` with a
/// `safeAreaBar`) clips at the bar on macOS 26 instead of blurring. Core
/// Animation's backdrop layer with its `variableBlur` filter does it on the
/// GPU, behind this view only, so the content under it never re-renders. Both
/// are private classes, reached by name (no private symbols are linked); on a
/// macOS that drops either, this draws nothing.
struct ProgressiveBlur: View {
    var radius: CGFloat = ProgressiveBlurMetrics.defaultRadius

    var body: some View {
        ProgressiveBlurRepresentable(radius: radius)
            .allowsHitTesting(false)
            .accessibilityHidden(true)
    }
}

enum ProgressiveBlurMetrics {
    static let defaultRadius: CGFloat = 20
    /// How the blur builds from bottom to top: the radius follows the distance up the
    /// strip raised to this power, so it starts faint and gathers toward the edge.
    /// 1 would be a straight ramp, which blurs hard right where the strip starts.
    static let rampExponent: Double = 3
}

private struct ProgressiveBlurRepresentable: NSViewRepresentable {
    let radius: CGFloat

    func makeNSView(context: Context) -> ProgressiveBlurView {
        ProgressiveBlurView()
    }

    func updateNSView(_ view: ProgressiveBlurView, context: Context) {
        view.radius = radius
    }
}

final class ProgressiveBlurView: NSView {
    var radius: CGFloat = 0 {
        didSet {
            guard radius != oldValue else { return }
            appliedHeight = nil
            needsLayout = true
        }
    }

    private let backdropLayer = (NSClassFromString("CABackdropLayer") as? CALayer.Type)?.init()
    /// The height the filter's mask was drawn for; it's redrawn only when that changes.
    private var appliedHeight: CGFloat?

    override init(frame: NSRect) {
        super.init(frame: frame)
        wantsLayer = true
        if let backdropLayer {
            layer?.addSublayer(backdropLayer)
        }
    }

    required init?(coder: NSCoder) { fatalError("init(coder:) isn't used") }

    /// Clicks and scrolls go to the content underneath.
    override func hitTest(_ point: NSPoint) -> NSView? { nil }

    override func layout() {
        super.layout()
        guard let backdropLayer else { return }
        CATransaction.begin()
        CATransaction.setDisableActions(true)
        backdropLayer.frame = bounds
        CATransaction.commit()
        guard bounds.height > 0, appliedHeight != bounds.height else { return }
        appliedHeight = bounds.height
        backdropLayer.filters = Self.variableBlur(radius: radius, height: bounds.height).map { [$0] }
    }

    private static func variableBlur(radius: CGFloat, height: CGFloat) -> NSObject? {
        guard let filterClass = NSClassFromString("CAFilter") as? NSObject.Type,
              let filter = filterClass
                .perform(NSSelectorFromString("filterWithType:"), with: "variableBlur")?
                .takeUnretainedValue() as? NSObject,
              let mask = blurMask(height: Int(height.rounded(.up)))
        else { return nil }
        filter.setValue(radius, forKey: "inputRadius")
        filter.setValue(mask, forKey: "inputMaskImage")
        // Keeps the edges from darkening where the blur samples past the layer.
        filter.setValue(true, forKey: "inputNormalizeEdges")
        return filter
    }

    /// The filter blurs by the mask's alpha: opaque at the top for the full radius,
    /// clear at the bottom for none, eased in along `ProgressiveBlurMetrics.rampExponent`.
    /// A one-pixel-wide column is enough; it stretches across the layer.
    static func blurMask(height: Int) -> CGImage? {
        let pixelHeight = max(height, 2)
        guard let context = CGContext(
            data: nil,
            width: 1,
            height: pixelHeight,
            bitsPerComponent: 8,
            bytesPerRow: 0,
            space: CGColorSpaceCreateDeviceRGB(),
            bitmapInfo: CGImageAlphaInfo.premultipliedLast.rawValue
        ) else { return nil }
        // Core Graphics counts rows up from the bottom.
        for row in 0..<pixelHeight {
            let distanceUp = (Double(row) + 0.5) / Double(pixelHeight)
            context.setFillColor(CGColor(gray: 0, alpha: pow(distanceUp, ProgressiveBlurMetrics.rampExponent)))
            context.fill(CGRect(x: 0, y: row, width: 1, height: 1))
        }
        return context.makeImage()
    }
}

// MARK: - Preview

// Xcode's static snapshot doesn't draw backdrop filters; the live canvas does.
#Preview("Progressive blur", traits: .fixedLayout(width: 480, height: 200)) {
    VStack(spacing: Spacing.sm) {
        ForEach(0..<6, id: \.self) { rowIndex in
            HStack(spacing: Spacing.md) {
                RoundedRectangle(cornerRadius: Sizing.radiusLarge)
                    .fill(rowIndex.isMultiple(of: 2) ? Color.accent : Color.primary)
                    .frame(width: 120, height: 24)
                Text("Row \(rowIndex + 1)")
                    .font(Typography.bodySmall)
                Spacer()
            }
        }
    }
    .padding(Spacing.lg)
    .frame(maxHeight: .infinity, alignment: .top)
    .overlay(alignment: .top) {
        ProgressiveBlur()
            .frame(height: 96)
    }
    .background(Color.windowBackground)
}
