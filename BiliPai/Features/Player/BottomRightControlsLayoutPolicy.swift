import Foundation

/// 上游 BottomRightControlsLayoutPolicy.kt 的 Swift 对照：右下角控制区按宽度档位布局。
struct BottomRightControlsLayout: Equatable {
    let rowSpacingDp: Int
    let menuOffsetYDp: Int
    let chipCornerRadiusDp: Int
    let chipFontSp: Int
    let chipHorizontalPaddingDp: Int
    let chipVerticalPaddingDp: Int
}

enum BottomRightControlsLayoutPolicy {
    static func resolve(widthDp: Int) -> BottomRightControlsLayout {
        if widthDp >= 1600 { return BottomRightControlsLayout(rowSpacingDp: 12, menuOffsetYDp: -12, chipCornerRadiusDp: 8, chipFontSp: 14, chipHorizontalPaddingDp: 12, chipVerticalPaddingDp: 7) }
        if widthDp >= 840 { return BottomRightControlsLayout(rowSpacingDp: 10, menuOffsetYDp: -11, chipCornerRadiusDp: 7, chipFontSp: 13, chipHorizontalPaddingDp: 11, chipVerticalPaddingDp: 6) }
        if widthDp >= 600 { return BottomRightControlsLayout(rowSpacingDp: 9, menuOffsetYDp: -10, chipCornerRadiusDp: 6, chipFontSp: 12, chipHorizontalPaddingDp: 10, chipVerticalPaddingDp: 6) }
        return BottomRightControlsLayout(rowSpacingDp: 8, menuOffsetYDp: -10, chipCornerRadiusDp: 6, chipFontSp: 12, chipHorizontalPaddingDp: 10, chipVerticalPaddingDp: 6)
    }
}