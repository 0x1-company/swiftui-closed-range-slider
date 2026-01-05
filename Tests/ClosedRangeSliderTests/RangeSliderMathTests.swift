import SwiftUI
import Testing
@testable import ClosedRangeSlider

@Test("Clamp returns in-range value")
func clamp_basic() async throws {
    #expect(RangeSliderMath.clamp(5, to: 0...10) == 5)
    #expect(RangeSliderMath.clamp(-1, to: 0...10) == 0)
    #expect(RangeSliderMath.clamp(11, to: 0...10) == 10)
}

@Test("Fraction/value mapping round-trips within tolerance")
func mapping_roundtrip() async throws {
    let bounds: ClosedRange<Double> = 0...100
    let values: [Double] = [0, 1, 12.5, 25, 37.5, 50, 62.5, 75, 87.5, 100]
    for v in values {
        let f = RangeSliderMath.fraction(value: v, in: bounds)
        let v2: Double = RangeSliderMath.value(forFraction: f, in: bounds)
        #expect(abs(v2 - v) < 1e-9)
    }
}

@Test("Position/value mapping is invertible")
func position_mapping_roundtrip() async throws {
    let totalWidth: CGFloat = 300
    let inset: CGFloat = 22
    let bounds: ClosedRange<Double> = 0...1
    let candidates: [Double] = stride(from: 0.0, through: 1.0, by: 0.1).map { $0 }
    for v in candidates {
        let x = RangeSliderMath.xPosition(for: v, totalWidth: totalWidth, leadingInset: inset, in: bounds)
        let v2: Double = RangeSliderMath.value(from: x, totalWidth: totalWidth, leadingInset: inset, in: bounds)
        #expect(abs(v2 - v) < 1e-9)
    }
}

@Test("Position to value clamps at edges")
func position_mapping_clamps() async throws {
    let totalWidth: CGFloat = 200
    let inset: CGFloat = 22
    let bounds: ClosedRange<Double> = 0...1
    // Far left
    let vLeft: Double = RangeSliderMath.value(from: -100, totalWidth: totalWidth, leadingInset: inset, in: bounds)
    #expect(abs(vLeft - bounds.lowerBound) < 1e-9)
    // Far right
    let vRight: Double = RangeSliderMath.value(from: inset + totalWidth + 100, totalWidth: totalWidth, leadingInset: inset, in: bounds)
    #expect(abs(vRight - bounds.upperBound) < 1e-9)
}

@Test("Zero track width mapping is safe")
func zero_width_mapping_safe() async throws {
    let bounds: ClosedRange<Double> = 0...1
    let inset: CGFloat = 22
    let width: CGFloat = 0
    let v: Double = RangeSliderMath.value(from: inset, totalWidth: width, leadingInset: inset, in: bounds)
    #expect(abs(v - bounds.lowerBound) < 1e-9)
}

// MARK: - Snap Tests

@Test("Snap rounds to nearest step from lowerBound")
func snap_rounds_to_nearest() async throws {
    // step=0.5, lowerBound=0
    #expect(abs(RangeSliderMath.snap(2.3, step: 0.5, lowerBound: 0.0) - 2.5) < 1e-9)
    #expect(abs(RangeSliderMath.snap(2.2, step: 0.5, lowerBound: 0.0) - 2.0) < 1e-9)
    #expect(abs(RangeSliderMath.snap(2.25, step: 0.5, lowerBound: 0.0) - 2.5) < 1e-9) // exactly half rounds away from zero
}

@Test("Snap with non-zero lowerBound")
func snap_non_zero_lower_bound() async throws {
    // step=0.5, lowerBound=0.1 → steps at 0.1, 0.6, 1.1, 1.6, ...
    #expect(abs(RangeSliderMath.snap(0.4, step: 0.5, lowerBound: 0.1) - 0.6) < 1e-9)
    #expect(abs(RangeSliderMath.snap(0.2, step: 0.5, lowerBound: 0.1) - 0.1) < 1e-9)
}

@Test("Snap returns unchanged when step is nil")
func snap_nil_step() async throws {
    #expect(abs(RangeSliderMath.snap(2.34, step: nil, lowerBound: 0.0) - 2.34) < 1e-9)
}

@Test("Snap returns unchanged when step is zero or negative")
func snap_zero_or_negative_step() async throws {
    #expect(abs(RangeSliderMath.snap(2.34, step: 0.0, lowerBound: 0.0) - 2.34) < 1e-9)
    #expect(abs(RangeSliderMath.snap(2.34, step: -1.0, lowerBound: 0.0) - 2.34) < 1e-9)
}

@Test("Snap with large step")
func snap_large_step() async throws {
    // step=10, value near boundaries
    #expect(abs(RangeSliderMath.snap(4.0, step: 10.0, lowerBound: 0.0) - 0.0) < 1e-9)
    #expect(abs(RangeSliderMath.snap(6.0, step: 10.0, lowerBound: 0.0) - 10.0) < 1e-9)
}

// MARK: - Edge Case Tests

@Test("Fraction with zero-span bounds returns 0")
func fraction_zero_span() async throws {
    let bounds: ClosedRange<Double> = 5...5
    let frac = RangeSliderMath.fraction(value: 5, in: bounds)
    #expect(abs(frac) < 1e-9)
}

@Test("Mapping with negative bounds")
func mapping_negative_bounds() async throws {
    let bounds: ClosedRange<Double> = -100...(-50)
    let candidates: [Double] = [-100, -90, -75, -60, -50]
    for v in candidates {
        let f = RangeSliderMath.fraction(value: v, in: bounds)
        let v2: Double = RangeSliderMath.value(forFraction: f, in: bounds)
        #expect(abs(v2 - v) < 1e-9)
    }
}

@Test("Mapping with offset positive bounds")
func mapping_offset_bounds() async throws {
    let bounds: ClosedRange<Double> = 50...150
    let candidates: [Double] = [50, 75, 100, 125, 150]
    for v in candidates {
        let f = RangeSliderMath.fraction(value: v, in: bounds)
        let v2: Double = RangeSliderMath.value(forFraction: f, in: bounds)
        #expect(abs(v2 - v) < 1e-9)
    }
}

@Test("Clamp with reversed comparison values")
func clamp_edge_values() async throws {
    #expect(RangeSliderMath.clamp(0, to: 0...0) == 0)
    #expect(RangeSliderMath.clamp(-100, to: -50...(-10)) == -50)
    #expect(RangeSliderMath.clamp(100, to: -50...(-10)) == -10)
}
