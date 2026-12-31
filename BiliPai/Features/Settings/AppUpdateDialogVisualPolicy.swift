import Foundation

/// 上游 AppUpdateDialogVisualPolicy.kt 的 Swift 对照：更新弹窗深色高对比文本与滚动区最大高度。
struct AppUpdateDialogTextColors: Equatable {
    let useHighContrastText: Bool
}

enum AppUpdateDialogVisualPolicy {
    static func resolveTextColors(isDarkTheme: Bool) -> AppUpdateDialogTextColors {
        AppUpdateDialogTextColors(useHighContrastText: isDarkTheme)
    }

    static func resolveScrollableContentMaxHeight(screenHeightDp: Int, heightFraction: Float, minHeightDp: Int, maxHeightDp: Int) -> Int {
        let raw = Int(Float(screenHeightDp) * heightFraction)
        return min(max(raw, minHeightDp), maxHeightDp)
    }
}