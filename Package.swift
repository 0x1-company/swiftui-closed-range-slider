// swift-tools-version: 6.2

import PackageDescription

let package = Package(
  name: "swiftui-closed-range-slider",
  platforms: [
    .iOS(.v18),
    .macOS(.v26),
  ],
  products: [
    .library(name: "ClosedRangeSlider", targets: ["ClosedRangeSlider"]),
  ],
  targets: [
    .target(name: "ClosedRangeSlider"),
    .testTarget(name: "ClosedRangeSliderTests", dependencies: [
      "ClosedRangeSlider"
    ]),
  ]
)
