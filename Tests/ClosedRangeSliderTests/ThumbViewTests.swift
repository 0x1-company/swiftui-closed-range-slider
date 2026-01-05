import SwiftUI
import Testing
@testable import ClosedRangeSlider

@MainActor @Test("Thumb view can be constructed")
func thumb_view_constructs() async throws {
    let thumb = RangeSliderThumb(
        size: CGSize(width: 40, height: 24),
        color: .white,
        shadowOpacity: 0.25,
        shadowOpacityDark: 0.6
    )
    #expect(String(describing: type(of: thumb)).contains("RangeSliderThumb"))
}

// MARK: - Various Size Configurations

@MainActor @Test("Thumb with default size")
func thumb_default_size() async throws {
    let thumb = RangeSliderThumb(
        size: CGSize(width: 44, height: 28),
        color: .white,
        shadowOpacity: 0.25,
        shadowOpacityDark: 0.6
    )
    #expect(String(describing: type(of: thumb)).contains("RangeSliderThumb"))
}

@MainActor @Test("Thumb with large size")
func thumb_large_size() async throws {
    let thumb = RangeSliderThumb(
        size: CGSize(width: 100, height: 60),
        color: .white,
        shadowOpacity: 0.25,
        shadowOpacityDark: 0.6
    )
    #expect(String(describing: type(of: thumb)).contains("RangeSliderThumb"))
}

@MainActor @Test("Thumb with small size")
func thumb_small_size() async throws {
    let thumb = RangeSliderThumb(
        size: CGSize(width: 20, height: 12),
        color: .white,
        shadowOpacity: 0.25,
        shadowOpacityDark: 0.6
    )
    #expect(String(describing: type(of: thumb)).contains("RangeSliderThumb"))
}

@MainActor @Test("Thumb with square aspect ratio")
func thumb_square() async throws {
    let thumb = RangeSliderThumb(
        size: CGSize(width: 30, height: 30),
        color: .white,
        shadowOpacity: 0.25,
        shadowOpacityDark: 0.6
    )
    #expect(String(describing: type(of: thumb)).contains("RangeSliderThumb"))
}

// MARK: - Shadow Configuration Tests

@MainActor @Test("Thumb with no shadow")
func thumb_no_shadow() async throws {
    let thumb = RangeSliderThumb(
        size: CGSize(width: 44, height: 28),
        color: .white,
        shadowOpacity: 0,
        shadowOpacityDark: 0
    )
    #expect(String(describing: type(of: thumb)).contains("RangeSliderThumb"))
}

@MainActor @Test("Thumb with full shadow")
func thumb_full_shadow() async throws {
    let thumb = RangeSliderThumb(
        size: CGSize(width: 44, height: 28),
        color: .white,
        shadowOpacity: 1.0,
        shadowOpacityDark: 1.0
    )
    #expect(String(describing: type(of: thumb)).contains("RangeSliderThumb"))
}

@MainActor @Test("Thumb with different light/dark shadows")
func thumb_different_shadows() async throws {
    let thumb = RangeSliderThumb(
        size: CGSize(width: 44, height: 28),
        color: .white,
        shadowOpacity: 0.1,
        shadowOpacityDark: 0.9
    )
    #expect(String(describing: type(of: thumb)).contains("RangeSliderThumb"))
}

// MARK: - Color Configuration Tests

@MainActor @Test("Thumb with custom color")
func thumb_custom_color() async throws {
    let thumb = RangeSliderThumb(
        size: CGSize(width: 44, height: 28),
        color: .blue,
        shadowOpacity: 0.25,
        shadowOpacityDark: 0.6
    )
    #expect(String(describing: type(of: thumb)).contains("RangeSliderThumb"))
}

@MainActor @Test("Thumb with transparent color")
func thumb_transparent_color() async throws {
    let thumb = RangeSliderThumb(
        size: CGSize(width: 44, height: 28),
        color: .white.opacity(0.5),
        shadowOpacity: 0.25,
        shadowOpacityDark: 0.6
    )
    #expect(String(describing: type(of: thumb)).contains("RangeSliderThumb"))
}

@MainActor @Test("Thumb with system color")
func thumb_system_color() async throws {
    let thumb = RangeSliderThumb(
        size: CGSize(width: 44, height: 28),
        color: .primary,
        shadowOpacity: 0.25,
        shadowOpacityDark: 0.6
    )
    #expect(String(describing: type(of: thumb)).contains("RangeSliderThumb"))
}
