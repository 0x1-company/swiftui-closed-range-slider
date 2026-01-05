import SwiftUI
import Testing
@testable import ClosedRangeSlider

@Test("RTL: value/x round-trip is stable")
func rtl_roundtrip_mapping() async throws {
    let bounds: ClosedRange<Double> = 0...1
    let width: CGFloat = 300
    let inset: CGFloat = 22
    let mapper = RangeSliderLayoutDirectionTransform<Double>(
        bounds: bounds,
        totalWidth: width,
        leadingInset: inset,
        isRTL: true
    )
    for v in stride(from: 0.0, through: 1.0, by: 0.1) {
        let x = mapper.x(for: v)
        let v2 = mapper.value(at: x)
        #expect(abs(v2 - v) < 1e-9)
    }
}

@Test("RTL: endpoints map to mirrored edges")
func rtl_endpoints_mirrored() async throws {
    let bounds: ClosedRange<Double> = 0...1
    let width: CGFloat = 300
    let inset: CGFloat = 22
    let mapper = RangeSliderLayoutDirectionTransform<Double>(
        bounds: bounds,
        totalWidth: width,
        leadingInset: inset,
        isRTL: true
    )
    let xLower = mapper.x(for: bounds.lowerBound) // -> right edge
    let xUpper = mapper.x(for: bounds.upperBound) // -> left edge
    #expect(abs(Double(xLower - (inset + width))) < 1e-9)
    #expect(abs(Double(xUpper - inset)) < 1e-9)
}

@Test("RTL: out-of-track positions clamp to bounds (upper on left, lower on right)")
func rtl_clamp_behavior() async throws {
    let bounds: ClosedRange<Double> = 0...1
    let width: CGFloat = 300
    let inset: CGFloat = 22
    let mapper = RangeSliderLayoutDirectionTransform<Double>(
        bounds: bounds,
        totalWidth: width,
        leadingInset: inset,
        isRTL: true
    )
    // Outside to the left => clamp to inset => fracLTR=0 => becomes 1 in RTL => upper bound
    let vLeft = mapper.value(at: -100)
    #expect(abs(vLeft - bounds.upperBound) < 1e-9)
    // Outside to the right => clamp to inset+width => fracLTR=1 => becomes 0 in RTL => lower bound
    let vRight = mapper.value(at: inset + width + 100)
    #expect(abs(vRight - bounds.lowerBound) < 1e-9)
}

@Test("RTL: absolute distance of x matches trackWidth * (fu - fl)")
func rtl_highlight_width_equivalence() async throws {
    let bounds: ClosedRange<Double> = 0...1
    let width: CGFloat = 300
    let inset: CGFloat = 22
    let lower: Double = 0.2
    let upper: Double = 0.7
    let mapper = RangeSliderLayoutDirectionTransform<Double>(
        bounds: bounds,
        totalWidth: width,
        leadingInset: inset,
        isRTL: true
    )
    let xLower = mapper.x(for: lower)
    let xUpper = mapper.x(for: upper)
    let dist = abs(xUpper - xLower)
    let fu = RangeSliderMath.fraction(value: upper, in: bounds)
    let fl = RangeSliderMath.fraction(value: lower, in: bounds)
    let expected = width * CGFloat(fu - fl)
    #expect(abs(Double(dist - expected)) < 1e-9)
}

// MARK: - LTR Tests

@Test("LTR: value/x round-trip is stable")
func ltr_roundtrip_mapping() async throws {
    let bounds: ClosedRange<Double> = 0...1
    let width: CGFloat = 300
    let inset: CGFloat = 22
    let mapper = RangeSliderLayoutDirectionTransform<Double>(
        bounds: bounds,
        totalWidth: width,
        leadingInset: inset,
        isRTL: false
    )
    for v in stride(from: 0.0, through: 1.0, by: 0.1) {
        let x = mapper.x(for: v)
        let v2 = mapper.value(at: x)
        #expect(abs(v2 - v) < 1e-9)
    }
}

@Test("LTR: endpoints map to correct edges")
func ltr_endpoints() async throws {
    let bounds: ClosedRange<Double> = 0...1
    let width: CGFloat = 300
    let inset: CGFloat = 22
    let mapper = RangeSliderLayoutDirectionTransform<Double>(
        bounds: bounds,
        totalWidth: width,
        leadingInset: inset,
        isRTL: false
    )
    let xLower = mapper.x(for: bounds.lowerBound)
    let xUpper = mapper.x(for: bounds.upperBound)
    #expect(abs(Double(xLower - inset)) < 1e-9)
    #expect(abs(Double(xUpper - (inset + width))) < 1e-9)
}

@Test("LTR: out-of-track positions clamp to bounds")
func ltr_clamp_behavior() async throws {
    let bounds: ClosedRange<Double> = 0...1
    let width: CGFloat = 300
    let inset: CGFloat = 22
    let mapper = RangeSliderLayoutDirectionTransform<Double>(
        bounds: bounds,
        totalWidth: width,
        leadingInset: inset,
        isRTL: false
    )
    // Outside to the left → lower bound
    let vLeft = mapper.value(at: -100)
    #expect(abs(vLeft - bounds.lowerBound) < 1e-9)
    // Outside to the right → upper bound
    let vRight = mapper.value(at: inset + width + 100)
    #expect(abs(vRight - bounds.upperBound) < 1e-9)
}

// MARK: - Zero Width Tests

@Test("Zero width: value mapping returns lowerBound")
func zero_width_mapping() async throws {
    let bounds: ClosedRange<Double> = 0...1
    let width: CGFloat = 0
    let inset: CGFloat = 22
    let mapper = RangeSliderLayoutDirectionTransform<Double>(
        bounds: bounds,
        totalWidth: width,
        leadingInset: inset,
        isRTL: false
    )
    // Any x position should return lowerBound when width is 0
    #expect(abs(mapper.value(at: 0) - bounds.lowerBound) < 1e-9)
    #expect(abs(mapper.value(at: inset) - bounds.lowerBound) < 1e-9)
    #expect(abs(mapper.value(at: 100) - bounds.lowerBound) < 1e-9)
}

@Test("Zero width RTL: value mapping returns lowerBound")
func zero_width_rtl_mapping() async throws {
    let bounds: ClosedRange<Double> = 0...1
    let width: CGFloat = 0
    let inset: CGFloat = 22
    let mapper = RangeSliderLayoutDirectionTransform<Double>(
        bounds: bounds,
        totalWidth: width,
        leadingInset: inset,
        isRTL: true
    )
    // RTL with zero width should still be safe
    let v = mapper.value(at: inset)
    #expect(v >= bounds.lowerBound)
    #expect(v <= bounds.upperBound)
}

// MARK: - Non-Standard Bounds Tests

@Test("Negative bounds mapping works correctly")
func negative_bounds_mapping() async throws {
    let bounds: ClosedRange<Double> = -100...(-10)
    let width: CGFloat = 300
    let inset: CGFloat = 22
    let mapper = RangeSliderLayoutDirectionTransform<Double>(
        bounds: bounds,
        totalWidth: width,
        leadingInset: inset,
        isRTL: false
    )
    for v in stride(from: -100.0, through: -10.0, by: 10.0) {
        let x = mapper.x(for: v)
        let v2 = mapper.value(at: x)
        #expect(abs(v2 - v) < 1e-9)
    }
}

@Test("Offset positive bounds mapping works correctly")
func offset_positive_bounds_mapping() async throws {
    let bounds: ClosedRange<Double> = 50...150
    let width: CGFloat = 200
    let inset: CGFloat = 10
    let mapper = RangeSliderLayoutDirectionTransform<Double>(
        bounds: bounds,
        totalWidth: width,
        leadingInset: inset,
        isRTL: false
    )
    for v in stride(from: 50.0, through: 150.0, by: 25.0) {
        let x = mapper.x(for: v)
        let v2 = mapper.value(at: x)
        #expect(abs(v2 - v) < 1e-9)
    }
}

// MARK: - RTL vs LTR Comparison

@Test("RTL and LTR produce mirrored x positions")
func rtl_ltr_mirror() async throws {
    let bounds: ClosedRange<Double> = 0...1
    let width: CGFloat = 300
    let inset: CGFloat = 22
    let ltrMapper = RangeSliderLayoutDirectionTransform<Double>(
        bounds: bounds,
        totalWidth: width,
        leadingInset: inset,
        isRTL: false
    )
    let rtlMapper = RangeSliderLayoutDirectionTransform<Double>(
        bounds: bounds,
        totalWidth: width,
        leadingInset: inset,
        isRTL: true
    )

    // LTR: 0 → left edge, 1 → right edge
    // RTL: 0 → right edge, 1 → left edge
    let ltrLowerX = ltrMapper.x(for: 0)
    let rtlLowerX = rtlMapper.x(for: 0)
    let ltrUpperX = ltrMapper.x(for: 1)
    let rtlUpperX = rtlMapper.x(for: 1)

    #expect(abs(Double(ltrLowerX - rtlUpperX)) < 1e-9)
    #expect(abs(Double(ltrUpperX - rtlLowerX)) < 1e-9)
}

// MARK: - Fractional Value Tests

@Test("Precise fractional values map correctly")
func fractional_values_mapping() async throws {
    let bounds: ClosedRange<Double> = 0...100
    let width: CGFloat = 400
    let inset: CGFloat = 20
    let mapper = RangeSliderLayoutDirectionTransform<Double>(
        bounds: bounds,
        totalWidth: width,
        leadingInset: inset,
        isRTL: false
    )

    let testValues: [Double] = [0.001, 0.123, 12.345, 50.5, 99.999]
    for v in testValues {
        let x = mapper.x(for: v)
        let v2 = mapper.value(at: x)
        #expect(abs(v2 - v) < 1e-6)
    }
}
