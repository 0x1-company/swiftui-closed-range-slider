import SwiftUI
import Testing
@testable import ClosedRangeSlider

@Test("Range update logic enforces min distance and snapping")
func resolver_update_rules() async throws {
    let bounds: ClosedRange<Double> = 0...10
    let step: Double = 0.5
    let minDistance: Double = 2
    var current: ClosedRange<Double> = 2...6

    current = RangeConstraintResolver.resolveLower(
        to: 5.1,
        current: current,
        in: bounds,
        step: step,
        minimumDistance: minDistance
    )
    #expect(abs(current.lowerBound - 4.0) < 1e-9)

    current = RangeConstraintResolver.resolveUpper(
        to: 3.0,
        current: current,
        in: bounds,
        step: step,
        minimumDistance: minDistance
    )
    #expect(abs(current.upperBound - (current.lowerBound + minDistance)) < 1e-9)
}

@Test("Negative step behaves as no snapping")
func negative_step_ignored() async throws {
    let bounds: ClosedRange<Double> = 0...10
    let step: Double = -0.5
    let minDistance: Double = 0
    let current: ClosedRange<Double> = 2.0...6.0

    let updated = RangeConstraintResolver.resolveLower(
        to: 2.34,
        current: current,
        in: bounds,
        step: step,
        minimumDistance: minDistance
    )
    #expect(abs(updated.lowerBound - 2.34) < 1e-9)
}

@Test("Excessive minimumDistance yields clamped, valid range")
func excessive_min_distance() async throws {
    let bounds: ClosedRange<Double> = 0...10
    let step: Double? = 0.5
    let minDistance: Double = 100
    var current: ClosedRange<Double> = 2...9

    current = RangeConstraintResolver.resolveLower(
        to: 5,
        current: current,
        in: bounds,
        step: step,
        minimumDistance: minDistance
    )
    #expect(current.lowerBound >= bounds.lowerBound)
    #expect(current.upperBound <= bounds.upperBound)
    #expect(current.lowerBound <= current.upperBound)

    current = RangeConstraintResolver.resolveUpper(
        to: 15,
        current: current,
        in: bounds,
        step: step,
        minimumDistance: minDistance
    )
    #expect(current.lowerBound >= bounds.lowerBound)
    #expect(current.upperBound <= bounds.upperBound)
    #expect(current.lowerBound <= current.upperBound)
}

@Test("Nudge helpers respect step, min distance and bounds")
func nudge_helpers_behavior() async throws {
    let bounds: ClosedRange<Double> = 0...10
    let step: Double? = 0.5
    let minDistance: Double = 2

    var current: ClosedRange<Double> = 2...6
    current = RangeConstraintResolver.nudgeLower(by: 0.76, current: current, in: bounds, step: step, minimumDistance: minDistance)
    #expect(abs(current.lowerBound - 3.0) < 1e-9)
    #expect(current.upperBound == 6.0)

    current = RangeConstraintResolver.nudgeUpper(by: -2.2, current: current, in: bounds, step: step, minimumDistance: minDistance)
    #expect(abs(current.upperBound - 5.0) < 1e-9)

    current = 0.5...1.0
    let current2 = RangeConstraintResolver.nudgeLower(by: -1.0, current: current, in: bounds, step: 0.1, minimumDistance: 0)
    #expect(abs(current2.lowerBound - bounds.lowerBound) < 1e-9)
}

@Test("Resolve(for:) equals resolveLower/resolveUpper")
func resolve_unified_equals_specific() async throws {
    let bounds: ClosedRange<Double> = 0...10
    let step: Double = 0.5
    let minDistance: Double = 1
    let current: ClosedRange<Double> = 3...7

    let lowerSpecific = RangeConstraintResolver.resolveLower(to: 2.8, current: current, in: bounds, step: step, minimumDistance: minDistance)
    let lowerUnified = RangeConstraintResolver.resolve(proposed: 2.8, for: .lower, current: current, in: bounds, step: step, minimumDistance: minDistance)
    #expect(abs(lowerSpecific.lowerBound - lowerUnified.lowerBound) < 1e-12)
    #expect(abs(lowerSpecific.upperBound - lowerUnified.upperBound) < 1e-12)

    let upperSpecific = RangeConstraintResolver.resolveUpper(to: 8.2, current: current, in: bounds, step: step, minimumDistance: minDistance)
    let upperUnified = RangeConstraintResolver.resolve(proposed: 8.2, for: .upper, current: current, in: bounds, step: step, minimumDistance: minDistance)
    #expect(abs(upperSpecific.lowerBound - upperUnified.lowerBound) < 1e-12)
    #expect(abs(upperSpecific.upperBound - upperUnified.upperBound) < 1e-12)
}

// MARK: - Nil Step Tests (Continuous Mode)

@Test("Nil step allows continuous values")
func nil_step_continuous() async throws {
    let bounds: ClosedRange<Double> = 0...10
    let step: Double? = nil
    let minDistance: Double = 0
    let current: ClosedRange<Double> = 2...6

    let updated = RangeConstraintResolver.resolveLower(
        to: 3.14159,
        current: current,
        in: bounds,
        step: step,
        minimumDistance: minDistance
    )
    #expect(abs(updated.lowerBound - 3.14159) < 1e-9)
}

// MARK: - Zero Minimum Distance Tests

@Test("Zero minimum distance allows thumbs to meet")
func zero_min_distance_allows_overlap() async throws {
    let bounds: ClosedRange<Double> = 0...10
    let step: Double? = nil
    let minDistance: Double = 0
    let current: ClosedRange<Double> = 2...6

    // Lower thumb can move to meet upper
    var updated = RangeConstraintResolver.resolveLower(
        to: 6,
        current: current,
        in: bounds,
        step: step,
        minimumDistance: minDistance
    )
    #expect(abs(updated.lowerBound - 6.0) < 1e-9)
    #expect(abs(updated.upperBound - 6.0) < 1e-9)

    // Upper thumb can move to meet lower
    updated = RangeConstraintResolver.resolveUpper(
        to: 2,
        current: 2...6,
        in: bounds,
        step: step,
        minimumDistance: minDistance
    )
    #expect(abs(updated.lowerBound - 2.0) < 1e-9)
    #expect(abs(updated.upperBound - 2.0) < 1e-9)
}

// MARK: - Bounds Boundary Tests

@Test("Lower thumb clamped to bounds.lowerBound")
func lower_clamped_to_lower_bound() async throws {
    let bounds: ClosedRange<Double> = 0...10
    let current: ClosedRange<Double> = 2...8

    let updated = RangeConstraintResolver.resolveLower(
        to: -5,
        current: current,
        in: bounds,
        step: nil,
        minimumDistance: 0
    )
    #expect(abs(updated.lowerBound - 0.0) < 1e-9)
}

@Test("Upper thumb clamped to bounds.upperBound")
func upper_clamped_to_upper_bound() async throws {
    let bounds: ClosedRange<Double> = 0...10
    let current: ClosedRange<Double> = 2...8

    let updated = RangeConstraintResolver.resolveUpper(
        to: 15,
        current: current,
        in: bounds,
        step: nil,
        minimumDistance: 0
    )
    #expect(abs(updated.upperBound - 10.0) < 1e-9)
}

// MARK: - Minimum Distance Priority Tests

@Test("Minimum distance takes priority over proposed value")
func min_distance_priority() async throws {
    let bounds: ClosedRange<Double> = 0...10
    let minDistance: Double = 3
    let current: ClosedRange<Double> = 2...8

    // Try to move lower to 7, but upper is 8, so max lower = 8 - 3 = 5
    let updated = RangeConstraintResolver.resolveLower(
        to: 7,
        current: current,
        in: bounds,
        step: nil,
        minimumDistance: minDistance
    )
    #expect(abs(updated.lowerBound - 5.0) < 1e-9)
}

@Test("Minimum distance with step snapping")
func min_distance_with_step() async throws {
    let bounds: ClosedRange<Double> = 0...10
    let step: Double = 1.0
    let minDistance: Double = 2
    let current: ClosedRange<Double> = 2...5

    // Try to move lower to 3.7 → snaps to 4, but 4 + 2 > 5, so lower = 3
    let updated = RangeConstraintResolver.resolveLower(
        to: 3.7,
        current: current,
        in: bounds,
        step: step,
        minimumDistance: minDistance
    )
    #expect(abs(updated.lowerBound - 3.0) < 1e-9)
}

// MARK: - Nudge Edge Cases

@Test("Nudge lower at bounds.lowerBound stays at bound")
func nudge_lower_at_lower_bound() async throws {
    let bounds: ClosedRange<Double> = 0...10
    let current: ClosedRange<Double> = 0...5

    let updated = RangeConstraintResolver.nudgeLower(
        by: -1,
        current: current,
        in: bounds,
        step: nil,
        minimumDistance: 0
    )
    #expect(abs(updated.lowerBound - 0.0) < 1e-9)
}

@Test("Nudge upper at bounds.upperBound stays at bound")
func nudge_upper_at_upper_bound() async throws {
    let bounds: ClosedRange<Double> = 0...10
    let current: ClosedRange<Double> = 5...10

    let updated = RangeConstraintResolver.nudgeUpper(
        by: 1,
        current: current,
        in: bounds,
        step: nil,
        minimumDistance: 0
    )
    #expect(abs(updated.upperBound - 10.0) < 1e-9)
}

// MARK: - Negative Bounds Tests

@Test("Resolver works with negative bounds")
func resolver_negative_bounds() async throws {
    let bounds: ClosedRange<Double> = -100...(-10)
    let current: ClosedRange<Double> = -80...(-30)

    var updated = RangeConstraintResolver.resolveLower(
        to: -60,
        current: current,
        in: bounds,
        step: nil,
        minimumDistance: 10
    )
    #expect(abs(updated.lowerBound - (-60.0)) < 1e-9)

    updated = RangeConstraintResolver.resolveUpper(
        to: -20,
        current: current,
        in: bounds,
        step: nil,
        minimumDistance: 10
    )
    #expect(abs(updated.upperBound - (-20.0)) < 1e-9)
}

// MARK: - Full Range Drag Simulation

@Test("Simulated drag from left to right updates correctly")
func simulated_drag_sequence() async throws {
    let bounds: ClosedRange<Double> = 0...100
    var current: ClosedRange<Double> = 20...80

    // Simulate dragging lower thumb from 20 to 50
    let dragPoints: [Double] = [25, 30, 35, 40, 45, 50]
    for point in dragPoints {
        current = RangeConstraintResolver.resolveLower(
            to: point,
            current: current,
            in: bounds,
            step: nil,
            minimumDistance: 10
        )
        #expect(current.lowerBound <= current.upperBound - 10)
        #expect(current.lowerBound >= bounds.lowerBound)
    }
    #expect(abs(current.lowerBound - 50.0) < 1e-9)
}
