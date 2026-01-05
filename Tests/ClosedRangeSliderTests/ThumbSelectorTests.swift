import SwiftUI
import Testing
@testable import ClosedRangeSlider

@Test("Active thumb is chosen by proximity when not overlapping")
func choose_active_thumb_by_proximity() async throws {
    let lowerX: CGFloat = 100
    let upperX: CGFloat = 200

    // 近い方のthumbが選択される（thumbが離れている場合）
    #expect(ThumbSelector.select(startX: 120, currentX: 120, lowerX: lowerX, upperX: upperX) == .lower)
    #expect(ThumbSelector.select(startX: 180, currentX: 180, lowerX: lowerX, upperX: upperX) == .upper)
}

@Test("When thumbs overlap, drag direction determines selection")
func choose_active_thumb_by_drag_direction_when_overlapping() async throws {
    let overlappedX: CGFloat = 150

    // thumbが重なっている状態で右にドラッグ → upper選択
    #expect(ThumbSelector.select(startX: overlappedX, currentX: 160, lowerX: overlappedX, upperX: overlappedX) == .upper)

    // thumbが重なっている状態で左にドラッグ → lower選択
    #expect(ThumbSelector.select(startX: overlappedX, currentX: 140, lowerX: overlappedX, upperX: overlappedX) == .lower)
}

@Test("When thumbs overlap and no drag movement, selection is deferred")
func defer_selection_when_overlapping_and_no_movement() async throws {
    let overlappedX: CGFloat = 150

    // thumbが重なっていてまだ動いていない → nil（選択保留）
    #expect(ThumbSelector.select(startX: overlappedX, currentX: overlappedX, lowerX: overlappedX, upperX: overlappedX) == nil)
}

// MARK: - Threshold Boundary Tests

@Test("Selection at exact threshold boundary prefers lower")
func selection_at_exact_distance_boundary() async throws {
    let lowerX: CGFloat = 100
    let upperX: CGFloat = 200
    let midpoint: CGFloat = 150

    // Exactly equidistant from both (within threshold) - drag direction determines
    #expect(ThumbSelector.select(startX: midpoint, currentX: midpoint + 2, lowerX: lowerX, upperX: upperX) == .upper)
    #expect(ThumbSelector.select(startX: midpoint, currentX: midpoint - 2, lowerX: lowerX, upperX: upperX) == .lower)
}

@Test("Selection when thumbs are nearly overlapping")
func selection_nearly_overlapping() async throws {
    // Thumbs very close but not exactly overlapping
    let lowerX: CGFloat = 150
    let upperX: CGFloat = 150.5 // within overlap threshold

    // Touch near lower → direction determines
    #expect(ThumbSelector.select(startX: lowerX, currentX: lowerX + 5, lowerX: lowerX, upperX: upperX) == .upper)
    #expect(ThumbSelector.select(startX: lowerX, currentX: lowerX - 5, lowerX: lowerX, upperX: upperX) == .lower)
}

@Test("Selection with small drag movement within threshold")
func selection_small_drag_within_threshold() async throws {
    let overlappedX: CGFloat = 150

    // Drag movement less than threshold → nil (deferred)
    #expect(ThumbSelector.select(startX: overlappedX, currentX: overlappedX + 0.5, lowerX: overlappedX, upperX: overlappedX) == nil)
    #expect(ThumbSelector.select(startX: overlappedX, currentX: overlappedX - 0.5, lowerX: overlappedX, upperX: overlappedX) == nil)
}

// MARK: - Edge Position Tests

@Test("Selection when touch is exactly on lower thumb")
func selection_touch_on_lower() async throws {
    let lowerX: CGFloat = 100
    let upperX: CGFloat = 200

    #expect(ThumbSelector.select(startX: lowerX, currentX: lowerX, lowerX: lowerX, upperX: upperX) == .lower)
}

@Test("Selection when touch is exactly on upper thumb")
func selection_touch_on_upper() async throws {
    let lowerX: CGFloat = 100
    let upperX: CGFloat = 200

    #expect(ThumbSelector.select(startX: upperX, currentX: upperX, lowerX: lowerX, upperX: upperX) == .upper)
}

@Test("Selection when touch is outside both thumbs")
func selection_touch_outside_thumbs() async throws {
    let lowerX: CGFloat = 100
    let upperX: CGFloat = 200

    // Touch far left of lower → closer to lower
    #expect(ThumbSelector.select(startX: 50, currentX: 50, lowerX: lowerX, upperX: upperX) == .lower)

    // Touch far right of upper → closer to upper
    #expect(ThumbSelector.select(startX: 250, currentX: 250, lowerX: lowerX, upperX: upperX) == .upper)
}

// MARK: - RTL-like Scenario (Lower > Upper positions)

@Test("Selection works when lower position > upper position (RTL)")
func selection_rtl_positions() async throws {
    // In RTL, lower value maps to right side (higher x), upper to left side (lower x)
    let lowerX: CGFloat = 200 // lower value at right
    let upperX: CGFloat = 100 // upper value at left

    // Touch near right (lower position) → lower
    #expect(ThumbSelector.select(startX: 180, currentX: 180, lowerX: lowerX, upperX: upperX) == .lower)

    // Touch near left (upper position) → upper
    #expect(ThumbSelector.select(startX: 120, currentX: 120, lowerX: lowerX, upperX: upperX) == .upper)
}

// MARK: - Continuous Drag Simulation

@Test("Continuous drag updates selection consistently")
func continuous_drag_selection() async throws {
    let lowerX: CGFloat = 100
    let upperX: CGFloat = 200

    // Start near lower and drag right
    let startX: CGFloat = 110
    var currentX: CGFloat = startX

    // Initial selection → lower (closer to lower)
    #expect(ThumbSelector.select(startX: startX, currentX: currentX, lowerX: lowerX, upperX: upperX) == .lower)

    // Continue dragging right - selection remains lower (determined at start)
    currentX = 150
    #expect(ThumbSelector.select(startX: startX, currentX: currentX, lowerX: lowerX, upperX: upperX) == .lower)

    currentX = 190
    #expect(ThumbSelector.select(startX: startX, currentX: currentX, lowerX: lowerX, upperX: upperX) == .lower)
}
