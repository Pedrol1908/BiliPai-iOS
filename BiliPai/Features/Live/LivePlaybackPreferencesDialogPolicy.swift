import Foundation

/// 上游 live/components/LivePlaybackPreferencesDialog.kt 的 Swift 对照：直播播放偏好弹层（四页 主/WiFi 画质/移动画质/CDN 主机；初始值 WiFi 10000、移动 250、SC 开、退出小窗开、自动戴牌关、CDN 空；保存门控 saving 防重入并按取消继续抛、失败用 userFriendly 文案与 w12_save_failed_retry 提示；主页面板最大高 0.78 屏高且带导航栏与 IME 内边距，侧栏模式满宽；tips 返回键与手势仅在主页面且非保存中生效；四页标题键、分组分隔缩进 16dp、画质提示与三开关文案键；画质选择同值仅返回、变更后按当前网络（WiFi 页需 WiFi，移动页需非 WiFi）触发 onQualityChanged 再回主；CDN 编辑先 normalizeLiveCdnHost 成功保存并触发刷新，失败显示 hostError）。
let LIVE_PREFS_DEFAULT_WIFI_QUALITY = 10000
let LIVE_PREFS_DEFAULT_MOBILE_QUALITY = 250
let LIVE_PREFS_DEFAULT_SUPER_CHAT = true
let LIVE_PREFS_DEFAULT_AUTO_MINI = true
let LIVE_PREFS_DEFAULT_AUTO_WEAR_MEDAL = false
let LIVE_PREFS_SHEET_MAX_HEIGHT_FRACTION: Float = 0.78
let LIVE_PREFS_DIVIDER_INDENT_DP: Float = 16

enum LivePlaybackPrefsPageSpec: String {
    case main = "MAIN"
    case wifiQuality = "WIFI_QUALITY"
    case mobileQuality = "MOBILE_QUALITY"
    case cdnHost = "CDN_HOST"
}

let LIVE_PREFS_TITLE_RESOURCES: [String: String] = [
    "MAIN": "w12_live_playback_prefs_title",
    "WIFI_QUALITY": "w12_live_wifi_quality",
    "MOBILE_QUALITY": "w12_live_mobile_quality",
    "CDN_HOST": "w12_live_cdn_host_title"
]

let LIVE_PREFS_LABEL_RESOURCES: [String: String] = [
    "wifiQuality": "w12_live_wifi_quality",
    "mobileQuality": "w12_live_mobile_quality",
    "cdnHost": "w12_live_cdn_host_title",
    "default": "w12_default",
    "qualityHint": "w12_live_quality_permission_hint",
    "autoMiniTitle": "w12_live_exit_pip_title",
    "autoMiniSubtitle": "w12_live_exit_pip_subtitle",
    "superChatTitle": "w12_live_show_sc_title",
    "autoWearMedalTitle": "w12_live_auto_wear_medal_title",
    "autoWearMedalSubtitle": "w12_live_auto_wear_medal_subtitle",
    "saveFailed": "w12_save_failed_retry"
]

func shouldStartLivePrefsSaveSpec(saving: Bool) -> Bool {
    !saving
}

func resolveLivePrefsSheetMaxHeightDpSpec(screenHeightDp: Float, isSideSheet: Bool) -> Float? {
    isSideSheet ? nil : screenHeightDp * LIVE_PREFS_SHEET_MAX_HEIGHT_FRACTION
}

func resolveLivePrefsBackToMainSpec(saving: Bool) -> String {
    saving ? "blocked" : "main"
}

func resolveLivePrefsTitleResourceSpec(page: String) -> String {
    LIVE_PREFS_TITLE_RESOURCES[page] ?? "w12_live_playback_prefs_title"
}

func shouldDismissOnBackPressSpec(saving: Bool, onMainPage: Bool) -> Bool {
    !saving && onMainPage
}

func shouldEnableSheetGesturesSpec(saving: Bool, onMainPage: Bool) -> Bool {
    !saving && onMainPage
}

func shouldEnableBackHandlerSpec(onMainPage: Bool) -> Bool {
    !onMainPage
}

func shouldShowHeaderBackSpec(onMainPage: Bool) -> Bool {
    !onMainPage
}

func shouldShowHeaderCloseSpec(isSideSheet: Bool, onMainPage: Bool) -> Bool {
    isSideSheet || onMainPage
}

func resolveLivePrefsCdnDisplaySpec(cdnHost: String?) -> String {
    guard let h = cdnHost, !h.trimmingCharacters(in: .whitespaces).isEmpty else { return "w12_default" }
    return h
}

func shouldApplyLiveQualityChangeSpec(selectedQuality: Int, currentQuality: Int) -> Bool {
    selectedQuality != currentQuality
}

func shouldTriggerQualityChangedForNetworkSpec(page: String, isWifi: Bool) -> Bool {
    switch page {
    case "WIFI_QUALITY": return isWifi
    case "MOBILE_QUALITY": return !isWifi
    default: return false
    }
}

func resolveLivePrefsCdnDraftInitSpec(cdnHost: String?) -> String {
    cdnHost ?? ""
}

func resolveLivePrefsMainEntriesSpec() -> [String] {
    ["wifiQuality", "mobileQuality", "cdnHost"]
}

func resolveLivePrefsMainSwitchesSpec() -> [String] {
    ["autoMini", "superChat", "autoWearMedal"]
}

func resolveLivePrefsPageAfterQualityChangeSpec() -> String {
    "MAIN"
}