import SwiftUI
import Testing
@testable import ClosedRangeSlider

@Test("Default style has expected metrics")
func default_style_metrics() async throws {
    let style = RangeSliderStyle.default
    #expect(style.trackHeight == 6)
    #expect(style.thumbSize.width == 44)
    #expect(style.thumbSize.height == 28)
    #expect(style.highlightColor == nil)
}

@Test("Default style has expected additional properties")
func default_style_additional_properties() async throws {
    let style = RangeSliderStyle.default
    #expect(style.verticalPadding == 16)
    #expect(abs(style.thumbShadowOpacity - 0.25) < 1e-9)
    #expect(abs(style.thumbShadowOpacityDark - 0.6) < 1e-9)
    #expect(style.trackColor == .secondary.opacity(0.6))
    #expect(style.thumbColor == .white)
}

// MARK: - Equatable Tests

@Test("Same styles are equal")
func equatable_same_styles() async throws {
    let style1 = RangeSliderStyle.default
    let style2 = RangeSliderStyle.default
    #expect(style1 == style2)
}

@Test("Different track heights are not equal")
func equatable_different_track_height() async throws {
    var style1 = RangeSliderStyle.default
    var style2 = RangeSliderStyle.default
    style2.trackHeight = 10
    #expect(style1 != style2)
}

@Test("Different thumb sizes are not equal")
func equatable_different_thumb_size() async throws {
    var style1 = RangeSliderStyle.default
    var style2 = RangeSliderStyle.default
    style2.thumbSize = CGSize(width: 50, height: 30)
    #expect(style1 != style2)
}

@Test("Different highlight colors are not equal")
func equatable_different_highlight_color() async throws {
    var style1 = RangeSliderStyle.default
    var style2 = RangeSliderStyle.default
    style2.highlightColor = .blue
    #expect(style1 != style2)
}

@Test("Different vertical padding are not equal")
func equatable_different_vertical_padding() async throws {
    var style1 = RangeSliderStyle.default
    var style2 = RangeSliderStyle.default
    style2.verticalPadding = 20
    #expect(style1 != style2)
}

@Test("Different shadow opacities are not equal")
func equatable_different_shadow_opacity() async throws {
    var style1 = RangeSliderStyle.default
    var style2 = RangeSliderStyle.default
    style2.thumbShadowOpacity = 0.5
    #expect(style1 != style2)
}

// MARK: - Custom Style Tests

@Test("Custom style can be created with all properties")
func custom_style_creation() async throws {
    let style = RangeSliderStyle(
        trackHeight: 10,
        thumbSize: CGSize(width: 50, height: 30),
        trackColor: .gray,
        thumbColor: .blue,
        highlightColor: .red,
        verticalPadding: 20,
        thumbShadowOpacity: 0.3,
        thumbShadowOpacityDark: 0.7
    )
    #expect(style.trackHeight == 10)
    #expect(style.thumbSize.width == 50)
    #expect(style.thumbSize.height == 30)
    #expect(style.trackColor == .gray)
    #expect(style.thumbColor == .blue)
    #expect(style.highlightColor == .red)
    #expect(style.verticalPadding == 20)
    #expect(abs(style.thumbShadowOpacity - 0.3) < 1e-9)
    #expect(abs(style.thumbShadowOpacityDark - 0.7) < 1e-9)
}

@Test("Style properties can be modified")
func style_mutation() async throws {
    var style = RangeSliderStyle.default

    style.trackHeight = 12
    #expect(style.trackHeight == 12)

    style.thumbSize = CGSize(width: 60, height: 40)
    #expect(style.thumbSize == CGSize(width: 60, height: 40))

    style.highlightColor = .orange
    #expect(style.highlightColor == .orange)
}
