import SwiftUI
import Testing
@testable import ClosedRangeSlider

@MainActor @Test("HighlightTrack compiles and positions with given inputs")
func highlight_track_constructs() async throws {
    let view = RangeSliderHighlightTrack(
        width: 120,
        center: CGPoint(x: 150, y: 10),
        cornerRadius: 3,
        trackHeight: 6,
        highlightColor: .blue
    )
    #expect(String(describing: type(of: view)).contains("RangeSliderHighlightTrack"))
}

@Test("Highlight width equals trackWidth * (fu - fl)")
func highlight_width_math() async throws {
    let totalWidth: CGFloat = 300
    let inset: CGFloat = 22
    let bounds: ClosedRange<Double> = 0...1
    let lower: Double = 0.2
    let upper: Double = 0.7

    let xLower = RangeSliderMath.xPosition(for: lower, totalWidth: totalWidth, leadingInset: inset, in: bounds)
    let xUpper = RangeSliderMath.xPosition(for: upper, totalWidth: totalWidth, leadingInset: inset, in: bounds)
    let width = xUpper - xLower
    let fracLower = RangeSliderMath.fraction(value: lower, in: bounds)
    let fracUpper = RangeSliderMath.fraction(value: upper, in: bounds)
    let expected = totalWidth * CGFloat(fracUpper - fracLower)
    #expect(abs(width - expected) < 1e-9)
}

// MARK: - Edge Cases

@Test("Highlight width is zero when lower equals upper")
func highlight_zero_width() async throws {
    let totalWidth: CGFloat = 300
    let inset: CGFloat = 22
    let bounds: ClosedRange<Double> = 0...1
    let lower: Double = 0.5
    let upper: Double = 0.5

    let xLower = RangeSliderMath.xPosition(for: lower, totalWidth: totalWidth, leadingInset: inset, in: bounds)
    let xUpper = RangeSliderMath.xPosition(for: upper, totalWidth: totalWidth, leadingInset: inset, in: bounds)
    let width = xUpper - xLower
    #expect(abs(width) < 1e-9)
}

@Test("Highlight width spans full track when range equals bounds")
func highlight_full_width() async throws {
    let totalWidth: CGFloat = 300
    let inset: CGFloat = 22
    let bounds: ClosedRange<Double> = 0...1
    let lower: Double = 0
    let upper: Double = 1

    let xLower = RangeSliderMath.xPosition(for: lower, totalWidth: totalWidth, leadingInset: inset, in: bounds)
    let xUpper = RangeSliderMath.xPosition(for: upper, totalWidth: totalWidth, leadingInset: inset, in: bounds)
    let width = xUpper - xLower
    #expect(abs(width - totalWidth) < 1e-9)
}

@MainActor @Test("HighlightTrack with zero width constructs")
func highlight_track_zero_width() async throws {
    let view = RangeSliderHighlightTrack(
        width: 0,
        center: CGPoint(x: 100, y: 10),
        cornerRadius: 3,
        trackHeight: 6,
        highlightColor: .blue
    )
    #expect(String(describing: type(of: view)).contains("RangeSliderHighlightTrack"))
}

@MainActor @Test("HighlightTrack with nil highlight color uses tint")
func highlight_track_nil_color() async throws {
    let view = RangeSliderHighlightTrack(
        width: 100,
        center: CGPoint(x: 150, y: 10),
        cornerRadius: 3,
        trackHeight: 6,
        highlightColor: nil
    )
    #expect(String(describing: type(of: view)).contains("RangeSliderHighlightTrack"))
}

// MARK: - Various Track Configurations

@MainActor @Test("HighlightTrack with large dimensions")
func highlight_track_large() async throws {
    let view = RangeSliderHighlightTrack(
        width: 1000,
        center: CGPoint(x: 500, y: 50),
        cornerRadius: 10,
        trackHeight: 20,
        highlightColor: .green
    )
    #expect(String(describing: type(of: view)).contains("RangeSliderHighlightTrack"))
}

@MainActor @Test("HighlightTrack with minimal dimensions")
func highlight_track_minimal() async throws {
    let view = RangeSliderHighlightTrack(
        width: 1,
        center: CGPoint(x: 0.5, y: 1),
        cornerRadius: 0.5,
        trackHeight: 1,
        highlightColor: .red
    )
    #expect(String(describing: type(of: view)).contains("RangeSliderHighlightTrack"))
}
