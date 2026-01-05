import SwiftUI

/// Pure functions that apply constraints (clamp/snap/minimum distance)
/// to derive a valid range from proposed values.
enum RangeConstraintResolver {
    /// Applies clamp, snap, and distance limit to a single value.
    /// - Parameters:
    ///   - proposed: The proposed value before constraints.
    ///   - bounds: The valid range for clamping.
    ///   - step: Optional step for snapping.
    ///   - limit: The distance limit value (maxLower for lower thumb, minUpper for upper thumb).
    ///   - limitFunc: The function to apply the limit (min for lower, max for upper).
    /// - Returns: The constrained value.
    private static func applyConstraints<V: BinaryFloatingPoint & Comparable>(
        proposed: V,
        bounds: ClosedRange<V>,
        step: V?,
        limit: V,
        limitFunc: (V, V) -> V
    ) -> V {
        var value = RangeSliderMath.clamp(proposed, to: bounds)
        value = RangeSliderMath.snap(value, step: step, lowerBound: bounds.lowerBound)
        value = limitFunc(value, limit)
        return RangeSliderMath.clamp(value, to: bounds)
    }

    /// Internal unifier: applies clamp/snap/minimum distance according to
    /// the active thumb.
    private static func resolveInternal<V: BinaryFloatingPoint & Comparable>(
        proposed: V,
        current: ClosedRange<V>,
        bounds: ClosedRange<V>,
        step: V?,
        minimumDistance: V,
        for thumb: ThumbSelector.ActiveThumb
    ) -> ClosedRange<V> {
        switch thumb {
        case .lower:
            let upper = current.upperBound
            let maxLower = upper - minimumDistance
            let lower = applyConstraints(
                proposed: proposed,
                bounds: bounds,
                step: step,
                limit: maxLower,
                limitFunc: min
            )
            return lower...upper
        case .upper:
            let lower = current.lowerBound
            let minUpper = lower + minimumDistance
            let upper = applyConstraints(
                proposed: proposed,
                bounds: bounds,
                step: step,
                limit: minUpper,
                limitFunc: max
            )
            return lower...upper
        }
    }

    /// Update lower value (returns range after constraints applied)
    static func resolveLower<V: BinaryFloatingPoint & Comparable>(
        to proposedLower: V,
        current: ClosedRange<V>,
        in bounds: ClosedRange<V>,
        step: V?,
        minimumDistance: V
    ) -> ClosedRange<V> {
        resolveInternal(
            proposed: proposedLower,
            current: current,
            bounds: bounds,
            step: step,
            minimumDistance: minimumDistance,
            for: .lower
        )
    }

    /// Update upper value (returns range after constraints applied)
    static func resolveUpper<V: BinaryFloatingPoint & Comparable>(
        to proposedUpper: V,
        current: ClosedRange<V>,
        in bounds: ClosedRange<V>,
        step: V?,
        minimumDistance: V
    ) -> ClosedRange<V> {
        resolveInternal(
            proposed: proposedUpper,
            current: current,
            bounds: bounds,
            step: step,
            minimumDistance: minimumDistance,
            for: .upper
        )
    }

    /// Update with explicit thumb (single entry point during drag)
    static func resolve<V: BinaryFloatingPoint & Comparable>(
        proposed value: V,
        for activeThumb: ThumbSelector.ActiveThumb,
        current: ClosedRange<V>,
        in bounds: ClosedRange<V>,
        step: V?,
        minimumDistance: V
    ) -> ClosedRange<V> {
        resolveInternal(
            proposed: value,
            current: current,
            bounds: bounds,
            step: step,
            minimumDistance: minimumDistance,
            for: activeThumb
        )
    }

    /// Accessibility nudge (lower)
    static func nudgeLower<V: BinaryFloatingPoint & Comparable>(
        by delta: V,
        current: ClosedRange<V>,
        in bounds: ClosedRange<V>,
        step: V?,
        minimumDistance: V
    ) -> ClosedRange<V> {
        let proposed = current.lowerBound + delta
        return resolveLower(
            to: proposed,
            current: current,
            in: bounds,
            step: step,
            minimumDistance: minimumDistance
        )
    }

    /// Accessibility nudge (upper)
    static func nudgeUpper<V: BinaryFloatingPoint & Comparable>(
        by delta: V,
        current: ClosedRange<V>,
        in bounds: ClosedRange<V>,
        step: V?,
        minimumDistance: V
    ) -> ClosedRange<V> {
        let proposed = current.upperBound + delta
        return resolveUpper(
            to: proposed,
            current: current,
            in: bounds,
            step: step,
            minimumDistance: minimumDistance
        )
    }
}

