import CoreGraphics
import Testing
@testable import BlissUI

/// The three tiers' shadows. Each is the same two shadows with different values, so a
/// surface that switches tiers keeps its content (and that content's state).
@MainActor
@Suite struct ElevationTests {
    @Test func liftAndSheetHaveNoContactShadow() {
        #expect(ElevationShadows(level: .lift, isDark: false).contact == .none)
        #expect(ElevationShadows(level: .sheet, isDark: true).contact == .none)
    }

    @Test func panelDeepensInDarkMode() {
        let light = ElevationShadows(level: .panel, isDark: false)
        let dark = ElevationShadows(level: .panel, isDark: true)
        #expect(light.spread == ElevationShadows.Shadow(opacity: 0.14, radius: 16, y: 6))
        #expect(dark.spread.opacity == 0.4)
        #expect(dark.contact == ElevationShadows.Shadow(opacity: 0.25, radius: 3, y: 1))
    }

    @Test func tiersRiseInOrder() {
        let radii = [Elevation.lift, .panel, .sheet].map { ElevationShadows(level: $0, isDark: false).spread.radius }
        #expect(radii == radii.sorted())
    }
}
