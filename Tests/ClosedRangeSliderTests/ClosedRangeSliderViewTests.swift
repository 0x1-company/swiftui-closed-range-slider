import SwiftUI
import Testing
@testable import ClosedRangeSlider

@MainActor @Test("ClosedRangeSlider can be constructed")
func construct_view() async throws {
    var range: ClosedRange<Double> = 0.2...0.7
    let binding = Binding(get: { range }, set: { range = $0 })
    let view = ClosedRangeSlider(binding, in: 0...1, step: 0.1, minimumDistance: 0.05)
    #expect(String(describing: type(of: view)).contains("ClosedRangeSlider"))
}

@MainActor @Test("Construct with formatter and style modifiers")
func construct_with_modifiers() async throws {
    var range: ClosedRange<Double> = 10...20
    let binding = Binding(get: { range }, set: { range = $0 })
    let view = ClosedRangeSlider(binding, in: 0...100)
        .rangeSliderValueFormatter { v in "\(Int(Double(v)))" }
        .rangeSliderTrackHeight(8)
        .rangeSliderThumbSize(CGSize(width: 40, height: 24))
        .rangeSliderTrackColor(.red)
        .rangeSliderThumbColor(.blue)
    #expect(String(describing: type(of: view)).contains("ClosedRangeSlider"))
}

@MainActor @Test("ClosedRangeSlider supports ClosedRange<Int> via convenience init")
func construct_int_view() async throws {
    var intRange: ClosedRange<Int> = 20...60
    let binding = Binding(get: { intRange }, set: { intRange = $0 })
    // Int API (uses Double internally)
    let view = ClosedRangeSlider(binding, in: 0...100, step: 1, minimumDistance: 0)
        .rangeSliderTint(.orange)
    #expect(String(describing: type(of: view)).contains("ClosedRangeSlider"))
}

// MARK: - Configuration Tests

@MainActor @Test("ClosedRangeSlider with nil step (continuous mode)")
func construct_continuous_view() async throws {
    var range: ClosedRange<Double> = 0.25...0.75
    let binding = Binding(get: { range }, set: { range = $0 })
    let view = ClosedRangeSlider(binding, in: 0...1, step: nil, minimumDistance: 0)
    #expect(String(describing: type(of: view)).contains("ClosedRangeSlider"))
}

@MainActor @Test("ClosedRangeSlider with minimum distance")
func construct_with_min_distance() async throws {
    var range: ClosedRange<Double> = 20...80
    let binding = Binding(get: { range }, set: { range = $0 })
    let view = ClosedRangeSlider(binding, in: 0...100, step: 1, minimumDistance: 10)
    #expect(String(describing: type(of: view)).contains("ClosedRangeSlider"))
}

@MainActor @Test("ClosedRangeSlider with onEditingChanged callback")
func construct_with_callback() async throws {
    var range: ClosedRange<Double> = 0.2...0.8
    var editingChangedCalled = false
    let binding = Binding(get: { range }, set: { range = $0 })
    let view = ClosedRangeSlider(binding, in: 0...1) { isEditing in
        editingChangedCalled = true
    }
    #expect(String(describing: type(of: view)).contains("ClosedRangeSlider"))
}

// MARK: - Modifier Chaining Tests

@MainActor @Test("All style modifiers can be chained")
func construct_with_all_modifiers() async throws {
    var range: ClosedRange<Double> = 30...70
    let binding = Binding(get: { range }, set: { range = $0 })
    let view = ClosedRangeSlider(binding, in: 0...100)
        .rangeSliderTint(.purple)
        .rangeSliderTrackHeight(10)
        .rangeSliderThumbSize(CGSize(width: 50, height: 30))
        .rangeSliderTrackColor(.gray)
        .rangeSliderThumbColor(.white)
        .rangeSliderValueFormatter { "\(Int($0))%" }
    #expect(String(describing: type(of: view)).contains("ClosedRangeSlider"))
}

// MARK: - Edge Case Configurations

@MainActor @Test("ClosedRangeSlider with range at bounds edges")
func construct_with_edge_range() async throws {
    var range: ClosedRange<Double> = 0...100
    let binding = Binding(get: { range }, set: { range = $0 })
    let view = ClosedRangeSlider(binding, in: 0...100)
    #expect(String(describing: type(of: view)).contains("ClosedRangeSlider"))
}

@MainActor @Test("ClosedRangeSlider with collapsed range (lower equals upper)")
func construct_with_collapsed_range() async throws {
    var range: ClosedRange<Double> = 50...50
    let binding = Binding(get: { range }, set: { range = $0 })
    let view = ClosedRangeSlider(binding, in: 0...100, minimumDistance: 0)
    #expect(String(describing: type(of: view)).contains("ClosedRangeSlider"))
}

@MainActor @Test("ClosedRangeSlider with negative bounds")
func construct_with_negative_bounds() async throws {
    var range: ClosedRange<Double> = -50...(-10)
    let binding = Binding(get: { range }, set: { range = $0 })
    let view = ClosedRangeSlider(binding, in: -100...0)
    #expect(String(describing: type(of: view)).contains("ClosedRangeSlider"))
}

@MainActor @Test("ClosedRangeSlider with large step value")
func construct_with_large_step() async throws {
    var range: ClosedRange<Double> = 0...100
    let binding = Binding(get: { range }, set: { range = $0 })
    let view = ClosedRangeSlider(binding, in: 0...100, step: 25)
    #expect(String(describing: type(of: view)).contains("ClosedRangeSlider"))
}

@MainActor @Test("ClosedRangeSlider with very small step value")
func construct_with_small_step() async throws {
    var range: ClosedRange<Double> = 0.01...0.99
    let binding = Binding(get: { range }, set: { range = $0 })
    let view = ClosedRangeSlider(binding, in: 0...1, step: 0.001)
    #expect(String(describing: type(of: view)).contains("ClosedRangeSlider"))
}

// MARK: - Int Convenience Init Tests

@MainActor @Test("Int slider with various step values")
func construct_int_with_steps() async throws {
    var intRange: ClosedRange<Int> = 10...90
    let binding = Binding(get: { intRange }, set: { intRange = $0 })
    let view = ClosedRangeSlider(binding, in: 0...100, step: 5, minimumDistance: 10)
    #expect(String(describing: type(of: view)).contains("ClosedRangeSlider"))
}

@MainActor @Test("Int slider with callback")
func construct_int_with_callback() async throws {
    var intRange: ClosedRange<Int> = 25...75
    let binding = Binding(get: { intRange }, set: { intRange = $0 })
    let view = ClosedRangeSlider(binding, in: 0...100) { isEditing in
        // callback
    }
    #expect(String(describing: type(of: view)).contains("ClosedRangeSlider"))
}
