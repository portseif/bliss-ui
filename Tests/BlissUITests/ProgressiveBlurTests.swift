import AppKit
import Testing
@testable import BlissUI

@MainActor
@Suite struct ProgressiveBlurTests {
    /// The filter blurs by the mask's alpha, so this is the blur's shape: nothing at
    /// the bottom, everything at the top, and faint for most of the way up.
    @Test func maskEasesInFromTheBottom() throws {
        let mask = try #require(ProgressiveBlurView.blurMask(height: 68))
        #expect(mask.width == 1)
        #expect(mask.height == 68)
        let bitmap = NSBitmapImageRep(cgImage: mask)
        // Bitmap rows count down from the top.
        let alphas = try (0..<68).map { row in try #require(bitmap.colorAt(x: 0, y: row)).alphaComponent }
        #expect(alphas.first ?? 0 > 0.95)
        #expect(alphas.last ?? 1 < 0.01)
        #expect(alphas[34] < 0.2)
        #expect(alphas == alphas.sorted(by: >))
    }

    /// A bar that hasn't been laid out yet still gets a mask.
    @Test func maskHasAMinimumHeight() {
        #expect(ProgressiveBlurView.blurMask(height: 0)?.height == 2)
    }
}
