//
//  Elevation.swift
//  BlissUI
//
//  The three shadows the library draws. Buttons and inputs draw none (their
//  depth is a hairline); everything that floats picks one of these tiers, so
//  a menu, a toast and a sheet agree on how far off the page they sit.
//

import SwiftUI

/// How far a surface floats above the page.
public enum Elevation {
    /// A card lifted while dragged, a chart callout: barely off the page.
    case lift
    /// A detached panel: a menu, a popup, a tooltip, a toast, a selection bar,
    /// a slide-out panel. A soft shadow plus a tight contact shadow.
    case panel
    /// A modal card: an `AppSheet`, the command palette.
    case sheet
}

extension View {
    /// Draws the tier's shadow(s). Never combine with `hasShadow` on a panel.
    public func elevation(_ level: Elevation) -> some View {
        modifier(ElevationModifier(level: level, strength: 1))
    }

    /// The tier's shadow, faded out while `isVisible` is false — for a surface
    /// that lifts and settles (a dragged row) without an `if` that would swap
    /// its identity, and with it any gesture in flight.
    func elevation(_ level: Elevation, isVisible: Bool) -> some View {
        modifier(ElevationModifier(level: level, strength: isVisible ? 1 : 0))
    }
}

/// Every tier is the same two shadows with different values, so switching tiers (a card
/// lifting while it's dragged) only changes the shadows. A `switch` over the tiers would
/// make each one a different view, and switching would replace the content, resetting its
/// state: a loaded image goes blank for a frame.
private struct ElevationModifier: ViewModifier {
    let level: Elevation
    /// Scales every shadow's opacity: 1 drawn, 0 hidden.
    let strength: Double
    @Environment(\.colorScheme) private var colorScheme

    func body(content: Content) -> some View {
        let shadows = ElevationShadows(level: level, isDark: colorScheme == .dark)
        content
            .shadow(color: .black.opacity(shadows.spread.opacity * strength), radius: shadows.spread.radius, y: shadows.spread.y)
            .shadow(color: .black.opacity(shadows.contact.opacity * strength), radius: shadows.contact.radius, y: shadows.contact.y)
    }
}

/// A tier's soft spread shadow and its tight contact shadow (none on lift and sheet).
struct ElevationShadows: Equatable {
    struct Shadow: Equatable {
        var opacity: Double
        var radius: CGFloat
        var y: CGFloat

        static let none = Shadow(opacity: 0, radius: 0, y: 0)
    }

    var spread: Shadow
    var contact: Shadow

    init(level: Elevation, isDark: Bool) {
        switch level {
        case .lift:
            spread = Shadow(opacity: 0.12, radius: 8, y: 2)
            contact = .none
        case .panel:
            spread = Shadow(opacity: isDark ? 0.4 : 0.14, radius: 16, y: 6)
            contact = Shadow(opacity: isDark ? 0.25 : 0.08, radius: 3, y: 1)
        case .sheet:
            spread = Shadow(opacity: 0.28, radius: 28, y: 14)
            contact = .none
        }
    }
}
