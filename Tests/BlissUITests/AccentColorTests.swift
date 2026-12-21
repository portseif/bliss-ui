import AppKit
import SwiftUI
import Testing
@testable import BlissUI

/// `Color.accent` reads the same `BlissAppearance.Keys` that `AppearanceSettings`
/// and `.blissTheme()` write, so a custom pick reaches every accent token.
@Suite(.serialized) struct AccentColorTests {
    /// The keys these tests write, restored afterwards so the test process's
    /// defaults are left as they were.
    static let touchedKeys = [
        BlissAppearance.Keys.theme,
        BlissAppearance.Keys.accentColorOverride,
        BlissAppearance.Keys.customAccentColorRed,
        BlissAppearance.Keys.customAccentColorGreen,
        BlissAppearance.Keys.customAccentColorBlue,
    ]

    @Test func customAccentWrittenWithAppearanceKeysChangesAccent() throws {
        let defaults = UserDefaults.standard
        let savedValues = Self.touchedKeys.map { defaults.object(forKey: $0) }
        defer {
            for (key, savedValue) in zip(Self.touchedKeys, savedValues) {
                defaults.set(savedValue, forKey: key)
            }
        }

        // The System theme leaves the accent to the user's pick.
        defaults.set(BlissTheme.system.id, forKey: BlissAppearance.Keys.theme)
        // Exactly what AppearanceSettings' @AppStorage bindings write.
        let customAccent = ThemeRGB(red: 0.8, green: 0.2, blue: 0.4)
        defaults.set(AccentColorOption.custom.rawValue, forKey: BlissAppearance.Keys.accentColorOverride)
        defaults.set(customAccent.red, forKey: BlissAppearance.Keys.customAccentColorRed)
        defaults.set(customAccent.green, forKey: BlissAppearance.Keys.customAccentColorGreen)
        defaults.set(customAccent.blue, forKey: BlissAppearance.Keys.customAccentColorBlue)

        let resolvedAccent = try #require(NSColor(Color.accent).usingColorSpace(.sRGB))
        let tolerance = 0.005
        #expect(abs(resolvedAccent.redComponent - customAccent.red) < tolerance)
        #expect(abs(resolvedAccent.greenComponent - customAccent.green) < tolerance)
        #expect(abs(resolvedAccent.blueComponent - customAccent.blue) < tolerance)
        #expect(AccentHue.effectiveAccentNSColor == customAccent.nsColor)
    }

    /// `Color.accentText` as it draws under `appearanceName`.
    private func accentText(in appearanceName: NSAppearance.Name) throws -> ThemeRGB {
        var resolved: NSColor?
        NSAppearance(named: appearanceName)?.performAsCurrentDrawingAppearance {
            resolved = NSColor(Color.accentText).usingColorSpace(.sRGB)
        }
        let color = try #require(resolved)
        return ThemeRGB(red: color.redComponent, green: color.greenComponent, blue: color.blueComponent)
    }

    /// Writes a custom accent under the System theme, runs `body`, then restores the keys.
    private func withCustomAccent(_ accent: ThemeRGB, _ body: () throws -> Void) rethrows {
        let defaults = UserDefaults.standard
        let savedValues = Self.touchedKeys.map { defaults.object(forKey: $0) }
        defer {
            for (key, savedValue) in zip(Self.touchedKeys, savedValues) {
                defaults.set(savedValue, forKey: key)
            }
        }
        defaults.set(BlissTheme.system.id, forKey: BlissAppearance.Keys.theme)
        defaults.set(AccentColorOption.custom.rawValue, forKey: BlissAppearance.Keys.accentColorOverride)
        defaults.set(accent.red, forKey: BlissAppearance.Keys.customAccentColorRed)
        defaults.set(accent.green, forKey: BlissAppearance.Keys.customAccentColorGreen)
        defaults.set(accent.blue, forKey: BlissAppearance.Keys.customAccentColorBlue)
        try body()
    }

    @Test func lightAccentTextDarkensInLightModeOnly() throws {
        let paleGreen = ThemeRGB(0x2BFF55)
        try withCustomAccent(paleGreen) {
            let lightText = try accentText(in: .aqua)
            #expect(StatusToneMath.contrast(lightText, ThemeRGB(0xFFFFFF)) >= 4.5)
            // Same hue: the channels keep their order and the green stays dominant.
            #expect(lightText.green > lightText.blue && lightText.blue > lightText.red)

            let darkText = try accentText(in: .darkAqua)
            let tolerance = 0.005
            #expect(abs(darkText.red - paleGreen.red) < tolerance)
            #expect(abs(darkText.green - paleGreen.green) < tolerance)
            #expect(abs(darkText.blue - paleGreen.blue) < tolerance)
        }
    }

    /// `color` as it draws under `appearanceName`.
    private func drawn(_ color: Color, in appearanceName: NSAppearance.Name) throws -> ThemeRGB {
        var resolved: NSColor?
        NSAppearance(named: appearanceName)?.performAsCurrentDrawingAppearance {
            resolved = NSColor(color).usingColorSpace(.sRGB)
        }
        let color = try #require(resolved)
        return ThemeRGB(red: color.redComponent, green: color.greenComponent, blue: color.blueComponent)
    }

    private func expectSame(_ first: ThemeRGB, _ second: ThemeRGB, sourceLocation: SourceLocation = #_sourceLocation) {
        let tolerance = 0.005
        #expect(abs(first.red - second.red) < tolerance, sourceLocation: sourceLocation)
        #expect(abs(first.green - second.green) < tolerance, sourceLocation: sourceLocation)
        #expect(abs(first.blue - second.blue) < tolerance, sourceLocation: sourceLocation)
    }

    @Test func paleAccentFillsDeeperInLightModeOnly() throws {
        let paleGreen = ThemeRGB(0x2BFF55)
        try withCustomAccent(paleGreen) {
            // Light mode: the switch track, selected dot and primary button take the
            // text tone, which stands out on white, with white on top of it.
            let lightFill = try drawn(Color.accent, in: .aqua)
            #expect(StatusToneMath.contrast(lightFill, ThemeRGB(0xFFFFFF)) >= 3)
            expectSame(lightFill, try accentText(in: .aqua))
            expectSame(try drawn(AccentHue.contrastForeground, in: .aqua), ThemeRGB(0xFFFFFF))

            // Dark mode keeps the neon, with near-black on it.
            expectSame(try drawn(Color.accent, in: .darkAqua), paleGreen)
            expectSame(try drawn(AccentHue.contrastForeground, in: .darkAqua), ThemeRGB(red: 0.1, green: 0.1, blue: 0.1))
        }
    }

    @Test func accentFillKeepsAnAccentThatStandsOut() throws {
        let deepBlue = ThemeRGB(0x1D4ED8)
        try withCustomAccent(deepBlue) {
            #expect(AccentHue.paleAccentLightFill == nil)
            expectSame(try drawn(Color.accent, in: .aqua), deepBlue)
            expectSame(try drawn(AccentHue.contrastForeground, in: .aqua), ThemeRGB(0xFFFFFF))
        }
    }

    @Test func accentTextKeepsAnAccentThatAlreadyReads() throws {
        let deepBlue = ThemeRGB(0x1D4ED8)
        try withCustomAccent(deepBlue) {
            let lightText = try accentText(in: .aqua)
            let tolerance = 0.005
            #expect(abs(lightText.red - deepBlue.red) < tolerance)
            #expect(abs(lightText.green - deepBlue.green) < tolerance)
            #expect(abs(lightText.blue - deepBlue.blue) < tolerance)
        }
    }
}
