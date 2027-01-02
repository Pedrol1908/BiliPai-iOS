import Foundation

/// 上游 video/ui/section/VideoActionSection.kt 的 Swift 对照：视频操作区（三连长按确认/抬手取消、分享文案回退、7 个基础操作数与 ≥6 项时收紧间距/内边距）。
let VIDEO_DETAIL_BASE_ACTION_COUNT = 7

func shouldStartTriplePressSpec(longPressConfirmed: Bool) -> Bool {
    longPressConfirmed
}

func shouldCancelTriplePressOnReleaseSpec(isTriplePressing: Bool, tripleCompleted: Bool) -> Bool {
    isTriplePressing && !tripleCompleted
}

func resolveVideoDetailShareActionTextSpec(shareCount: Int, formattedCount: String, shareFallbackLabel: String = "分享") -> String {
    shareCount > 0 ? formattedCount : shareFallbackLabel
}

func resolveVideoDetailActionRowItemSpacingSpec(actionCount: Int) -> Float {
    actionCount >= 6 ? 0 : 2
}

func resolveVideoDetailActionButtonHorizontalPaddingSpec(actionCount: Int) -> Float {
    actionCount >= 6 ? 2 : 4
}