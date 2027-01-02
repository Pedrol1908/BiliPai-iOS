import Foundation

/// 上游 settings/ui/SettingsPageScaffold.kt 的 Swift 对照：设置页脚手架（滚动内边距合成、24dp 顶部显露与 32dp 方向阈值、二级页返回不追加父级文字胶囊）。
let SETTINGS_BOTTOM_BAR_TOP_REVEAL_THRESHOLD_DP: Float = 24
let SETTINGS_BOTTOM_BAR_DIRECTION_THRESHOLD_DP: Float = 32

struct SettingsScrollContentPaddingSpec: Equatable {
    var start: Float
    var top: Float
    var end: Float
    var bottom: Float
}

func resolveSettingsScrollContentPaddingSpec(localTopPaddingDp: Float, extraTop: Float = 0, extraBottom: Float = 0, extraHorizontal: Float = 0, extraVertical: Float = 0) -> SettingsScrollContentPaddingSpec {
    SettingsScrollContentPaddingSpec(start: extraHorizontal, top: localTopPaddingDp + extraTop + extraVertical, end: extraHorizontal, bottom: extraBottom + extraVertical)
}

func resolveSettingsSubpageBackLabelSpec(owner: String?, hasPersistentPanes: Bool, screenWidthDp: Int, settingsLabelText: String, currentPageTitle: String = "") -> String? {
    nil
}