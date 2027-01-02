import Foundation

/// 上游 web/ExternalWebFallback.kt 的 Swift 对照：外部浏览器回退（Custom Tabs intent 常量与配色/分享项、探测通用浏览器、B 站域名判定内外部打开）。
let CUSTOM_TABS_SERVICE_ACTION = "android.support.customtabs.action.CustomTabsService"
let CUSTOM_TABS_EXTRA_SESSION = "android.support.customtabs.extra.SESSION"
let CUSTOM_TABS_EXTRA_TOOLBAR_COLOR = "android.support.customtabs.extra.TOOLBAR_COLOR"
let CUSTOM_TABS_EXTRA_COLOR_SCHEME = "androidx.browser.customtabs.extra.COLOR_SCHEME"
let CUSTOM_TABS_EXTRA_SHARE_STATE = "androidx.browser.customtabs.extra.SHARE_STATE"
let GENERIC_BROWSER_PROBE_URL = "https://example.invalid/"

struct ExternalWebFallbackSpec: Equatable {
    var url: String
    var useCustomTabs: Bool
    var usesDarkColorScheme: Bool
    var shareStateOn: Bool = true
    var fallsBackToGenericBrowser: Bool
}

func isBilibiliWebHost(_ host: String?) -> Bool {
    let h = (host ?? "").lowercased()
    return h.hasSuffix("bilibili.com") || h == "b23.tv" || h.hasSuffix(".b23.tv")
}

func resolveExternalWebFallbackSpec(url: String, customTabsAvailable: Bool, isDarkTheme: Bool, host: String?) -> ExternalWebFallbackSpec {
    let trimmed = url.trimmingCharacters(in: .whitespacesAndNewlines)
    let keepInternal = isBilibiliWebHost(host)
    return ExternalWebFallbackSpec(url: trimmed, useCustomTabs: customTabsAvailable && !keepInternal, usesDarkColorScheme: isDarkTheme, fallsBackToGenericBrowser: !customTabsAvailable)
}

func resolveExternalWebColorSchemeExtra(isDarkTheme: Bool) -> Int { isDarkTheme ? 2 : 1 }
func resolveExternalWebShareStateExtra() -> Int { 1 }