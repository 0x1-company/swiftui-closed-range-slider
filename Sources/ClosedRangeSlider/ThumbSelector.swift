import SwiftUI

/// Utility to determine which thumb (lower/upper) should be active.
enum ThumbSelector {
    enum ActiveThumb { case lower, upper }

    /// thumbが重なっているかを判定する閾値
    private static let overlapThreshold: CGFloat = 1.0

    /// ドラッグ方向を考慮したthumb選択
    /// - Parameters:
    ///   - startX: ドラッグ開始位置
    ///   - currentX: 現在のドラッグ位置
    ///   - lowerX: lower thumbのX座標
    ///   - upperX: upper thumbのX座標
    /// - Returns: 選択されたthumb。方向不明で保留の場合はnil
    static func select(
        startX: CGFloat,
        currentX: CGFloat,
        lowerX: CGFloat,
        upperX: CGFloat
    ) -> ActiveThumb? {
        let distToLower = abs(startX - lowerX)
        let distToUpper = abs(startX - upperX)

        // thumbが重なっていない場合は近い方を選択
        if abs(distToLower - distToUpper) > overlapThreshold {
            return distToLower <= distToUpper ? .lower : .upper
        }

        // thumbが重なっている場合はドラッグ方向で判定
        let dragDelta = currentX - startX
        if dragDelta > overlapThreshold {
            return .upper  // 右方向
        } else if dragDelta < -overlapThreshold {
            return .lower  // 左方向
        }

        // まだ方向不明 → 選択保留
        return nil
    }
}

