import Foundation

/// 上游 widget/KeepsakeMoodWidgetProvider.kt 的 Swift 对照：每日纪念情绪小组件（prefs 名 keepsake_mood_widget、manual_offset 键与 10000 取模轮换、ACTION_SHUFFLE 广播、5000ms 任务超时、空组件忽略更新、问候拼接「问候 · 徽章」、三类 PendingIntent 请求码 201/202/203 与 shuffle 深链）。
let KEEPSAKE_MOOD_WIDGET_TAG = "KeepsakeMoodWidget"
let KEEPSAKE_MOOD_WIDGET_PREFS_NAME = "keepsake_mood_widget"
let KEEPSAKE_MOOD_WIDGET_KEY_MANUAL_OFFSET = "manual_offset"
let KEEPSAKE_MOOD_WIDGET_ACTION_SHUFFLE = "com.android.purebilibili.widget.KEEPSAKE_SHUFFLE"
let KEEPSAKE_MOOD_WIDGET_SHUFFLE_DATA_URI = "bilipai-widget://keepsake/shuffle"
let KEEPSAKE_MOOD_WIDGET_UPDATE_TIMEOUT_MS: Int64 = 5000
let KEEPSAKE_MOOD_WIDGET_MANUAL_OFFSET_MODULO = 10_000
let KEEPSAKE_MOOD_WIDGET_REQUEST_CODE_RECAP = 203
let KEEPSAKE_MOOD_WIDGET_REQUEST_CODE_VIDEO = 201
let KEEPSAKE_MOOD_WIDGET_REQUEST_CODE_SHUFFLE = 202

func resolveKeepsakeWidgetNextManualOffsetSpec(current: Int) -> Int {
    ((current + 1) % KEEPSAKE_MOOD_WIDGET_MANUAL_OFFSET_MODULO + KEEPSAKE_MOOD_WIDGET_MANUAL_OFFSET_MODULO) % KEEPSAKE_MOOD_WIDGET_MANUAL_OFFSET_MODULO
}

func shouldIgnoreKeepsakeWidgetUpdateSpec(widgetIdsEmpty: Bool) -> Bool {
    widgetIdsEmpty
}

func shouldHandleKeepsakeWidgetShuffleIntentSpec(action: String?) -> Bool {
    action == KEEPSAKE_MOOD_WIDGET_ACTION_SHUFFLE
}

func resolveKeepsakeWidgetGreetingTextSpec(greeting: String, badge: String) -> String {
    "\(greeting) · \(badge)"
}

func shouldUseKeepsakeWidgetRecapIntentSpec(hasDeepLink: Bool) -> Bool {
    hasDeepLink
}

func resolveKeepsakeWidgetBadgeTextSpec(greeting: String, badge: String) -> String {
    "\(greeting) · \(badge)"
}