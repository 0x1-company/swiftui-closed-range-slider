import SwiftUI

/// Highlighted portion of the track between lower/upper thumbs.
struct RangeSliderHighlightTrack: View {
    let width: CGFloat
    let center: CGPoint
    let cornerRadius: CGFloat
    let trackHeight: CGFloat
    let highlightColor: Color?

    var body: some View {
        filledShape
            .frame(width: max(width, 0), height: trackHeight)
            .position(x: center.x, y: center.y)
    }

    /// Returns the shape filled with appropriate color.
    /// Uses explicit highlightColor if set, otherwise falls back to system tint.
    @ViewBuilder
    private var filledShape: some View {
        let shape = RoundedRectangle(cornerRadius: cornerRadius)
        if let highlightColor {
            shape.fill(highlightColor)
        } else {
            shape.fill(.tint)
        }
    }
}
