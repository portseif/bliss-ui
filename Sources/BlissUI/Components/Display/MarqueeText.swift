//
//  MarqueeText.swift
//  BlissUI
//

import SwiftUI

/// One line of text that fades out at its trailing edge when it doesn't fit, instead of
/// ending in "…", and runs like a ticker while it's hovered: the line moves left with a
/// second copy following a gap behind it, and loops for as long as the pointer stays.
/// Text that fits draws like a plain `Text`.
///
///     MarqueeText(verbatim: board.name)
///         .font(Typography.bodySmallSemibold)
///         .frame(maxWidth: 240)
///
/// It takes the space a one-line `Text` would, so frames, `layoutPriority` and fonts
/// work the same. Inside a row that tracks its own hover (a menu row), pass `isActive`
/// so pointing anywhere on the row starts the ticker. Under Reduce Motion it only fades.
public struct MarqueeText: View {
    private let text: Text
    private let isActive: Bool?

    @State private var isHovering = false
    @State private var fullWidth: CGFloat = 0
    @State private var visibleWidth: CGFloat = 0
    /// When the ticker started moving; nil while it rests at the start.
    @State private var tickerStart: Date?
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    /// - Parameters:
    ///   - text: The line.
    ///   - isActive: Runs while true; nil runs while the text itself is hovered.
    public init(_ text: Text, isActive: Bool? = nil) {
        self.text = text
        self.isActive = isActive
    }

    /// - Parameters:
    ///   - title: Looked up in your app's strings like `Text("…")`.
    ///   - isActive: Runs while true; nil runs while the text itself is hovered.
    public init(_ title: LocalizedStringKey, isActive: Bool? = nil) {
        self.init(Text(title), isActive: isActive)
    }

    /// - Parameters:
    ///   - content: Shown as is, never looked up (a name the user typed).
    ///   - isActive: Runs while true; nil runs while the text itself is hovered.
    public init(verbatim content: String, isActive: Bool? = nil) {
        self.init(Text(verbatim: content), isActive: isActive)
    }

    private var overflows: Bool {
        fullWidth - visibleWidth > MarqueeTextMetrics.overflowThreshold
    }

    private var isRunning: Bool { (isActive ?? isHovering) && overflows && !reduceMotion }

    public var body: some View {
        // The hidden copy sizes the view like a one-line Text; the visible line is drawn at
        // its full width on top and slides under the fade mask, with a second copy a gap
        // behind it so the loop wraps where the two look the same.
        text
            .lineLimit(1)
            .hidden()
            .overlay(alignment: .leading) {
                // Each frame places the line by the time it has been moving, so stopping is
                // just pausing the timeline and the line is back at its start.
                TimelineView(.animation(paused: tickerStart == nil)) { timeline in
                    HStack(spacing: MarqueeTextMetrics.loopGap) {
                        text
                            .lineLimit(1)
                            .fixedSize()
                            .onGeometryChange(for: CGFloat.self) { $0.size.width } action: { fullWidth = $0 }
                        if overflows {
                            text
                                .lineLimit(1)
                                .fixedSize()
                                .accessibilityHidden(true)
                        }
                    }
                    .fixedSize()
                    .offset(x: tickerOffset(at: timeline.date))
                }
                .allowsHitTesting(false)
            }
            .onGeometryChange(for: CGFloat.self) { $0.size.width } action: { visibleWidth = $0 }
            .mask { fadeMask }
            .contentShape(.rect)
            .onHover { isHovering = $0 }
            .task(id: isRunning) { await runTicker() }
    }

    /// Opaque where the text shows, clear at an edge the text runs past: the trailing
    /// edge at rest, both while it moves.
    private var fadeMask: some View {
        let fadeFraction = visibleWidth > 0 ? min(MarqueeTextMetrics.fadeWidth / visibleWidth, 0.5) : 0
        return LinearGradient(
            stops: [
                Gradient.Stop(color: overflows && tickerStart != nil ? .clear : .black, location: 0),
                Gradient.Stop(color: .black, location: fadeFraction),
                Gradient.Stop(color: .black, location: 1 - fadeFraction),
                Gradient.Stop(color: overflows ? .clear : .black, location: 1),
            ],
            startPoint: .leading,
            endPoint: .trailing
        )
    }

    /// How far left the line sits at `date`: it moves at `speed` and wraps every text width
    /// plus the gap, where the second copy has taken the first one's place, so the restart
    /// doesn't show.
    private func tickerOffset(at date: Date) -> CGFloat {
        guard let tickerStart else { return 0 }
        let loopDistance = fullWidth + MarqueeTextMetrics.loopGap
        let travelled = CGFloat(date.timeIntervalSince(tickerStart)) * MarqueeTextMetrics.speed
        return -travelled.truncatingRemainder(dividingBy: loopDistance)
    }

    /// Starts the ticker a moment after it becomes active. Going inactive cancels the wait,
    /// and the next run puts the line back at its start.
    private func runTicker() async {
        guard isRunning else {
            tickerStart = nil
            return
        }
        try? await Task.sleep(for: MarqueeTextMetrics.startDelay)
        guard !Task.isCancelled else { return }
        tickerStart = .now
    }
}

enum MarqueeTextMetrics {
    /// The fade at a cut edge.
    static let fadeWidth: CGFloat = 24
    /// The space between the line and the copy that follows it.
    static let loopGap: CGFloat = 32
    /// Points per second, slow enough to read along.
    static let speed: CGFloat = 40
    /// Overflow smaller than this counts as fitting (rounding in the two measurements).
    static let overflowThreshold: CGFloat = 0.5
    static let startDelay: Duration = .milliseconds(400)
}

#Preview("Marquee text", traits: .fixedLayout(width: 320, height: 120)) {
    VStack(alignment: .leading, spacing: Spacing.md) {
        MarqueeText(verbatim: "Quarterly planning board for the onboarding redesign")
            .font(Typography.bodySmallSemibold)
            .frame(maxWidth: 200, alignment: .leading)
        MarqueeText(verbatim: "Fits as it is")
            .font(Typography.bodySmall)
            .frame(maxWidth: 200, alignment: .leading)
        MarqueeText(verbatim: "Always running, as a hovered menu row would", isActive: true)
            .font(Typography.bodySmall)
            .foregroundStyle(.secondary)
            .frame(maxWidth: 200, alignment: .leading)
    }
    .padding(Spacing.lg)
    .blissTheme()
}
