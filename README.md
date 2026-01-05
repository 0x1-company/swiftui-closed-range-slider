# ClosedRangeSlider

A SwiftUI control for selecting a continuous range of numeric values with two draggable thumbs.

[![CI](https://github.com/tomokisun/swiftui-closed-range-slider/actions/workflows/ci.yml/badge.svg)](https://github.com/tomokisun/swiftui-closed-range-slider/actions/workflows/ci.yml)
[![Swift 6.2](https://img.shields.io/badge/Swift-6.2-orange.svg)](https://swift.org)
[![Platform](https://img.shields.io/badge/platform-iOS%2018%20%7C%20macOS%2026-blue.svg)](https://developer.apple.com)

## Features

- Two draggable thumbs for lower and upper bounds
- Support for both `Double` and `Int` ranges
- Configurable step increments for discrete values
- Minimum distance constraint between thumbs
- Customizable appearance (colors, sizes)
- RTL layout support
- VoiceOver accessibility support

## Requirements

- iOS 18.0+
- macOS 26+
- Swift 6.2+

## Installation

### Swift Package Manager

Add the following to your `Package.swift`:

```swift
dependencies: [
    .package(url: "https://github.com/tomokisun/swiftui-closed-range-slider.git", from: "1.0.0")
]
```

Or add it via Xcode: **File > Add Package Dependencies...** and enter the repository URL.

## Usage

### Basic Usage

```swift
import ClosedRangeSlider

struct ContentView: View {
    @State private var price: ClosedRange<Double> = 20...60

    var body: some View {
        VStack(spacing: 24) {
            Text("Price: \(Int(price.lowerBound)) – \(Int(price.upperBound))")
            ClosedRangeSlider($price, in: 0...100, step: 1)
        }
        .padding()
    }
}
```

### Integer Ranges

```swift
@State private var ageRange: ClosedRange<Int> = 18...65

ClosedRangeSlider($ageRange, in: 0...100, step: 1)
```

### With Minimum Distance

Ensure a minimum gap between the two thumbs:

```swift
ClosedRangeSlider($range, in: 0...100, minimumDistance: 10)
```

### Editing Callback

React to drag start and end events:

```swift
ClosedRangeSlider($range, in: 0...100) { isEditing in
    if isEditing {
        // User started dragging
    } else {
        // User finished dragging
    }
}
```

## Customization

### Tint Color

```swift
ClosedRangeSlider($range, in: 0...100)
    .rangeSliderTint(.orange)
```

### Track Appearance

```swift
ClosedRangeSlider($range, in: 0...100)
    .rangeSliderTrackHeight(8)
    .rangeSliderTrackColor(.gray.opacity(0.3))
```

### Thumb Appearance

```swift
ClosedRangeSlider($range, in: 0...100)
    .rangeSliderThumbSize(CGSize(width: 28, height: 28))
    .rangeSliderThumbColor(.blue)
```

### Custom Value Formatter

For accessibility labels:

```swift
ClosedRangeSlider($range, in: 0...100)
    .rangeSliderValueFormatter { value in
        "$\(Int(value))"
    }
```

## License

MIT License
