import Foundation

/// 上游 web/BrowserWebView.kt 的 Swift 对照：内置 WebView（统一移动端 UA、按应用深浅主题提供 prefers-color-scheme 上下文、短视频申诉页 URL 识别与滚动边界回调）。
let BROWSER_MOBILE_USER_AGENT = "Mozilla/5.0 (Linux; Android 14; Pixel 8) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/124.0.0.0 Mobile Safari/537.36"

func isShortReviewReportUrl(_ url: String) -> Bool {
    guard let components = URLComponents(string: url), components.scheme?.lowercased() == "https", components.host?.lowercased() == "www.bilibili.com" else { return false }
    let path = (components.path).trimmingCharacters(in: CharacterSet(charactersIn: "/"))
    if path != "appeal" { return false }
    let type = components.queryItems?.first { $0.name == "type" }?.value
    return type == "shortComment"
}

struct BrowserWebViewConfigSpec: Equatable {
    var userAgent: String = BROWSER_MOBILE_USER_AGENT
    var darkTheme: Bool
    var usesThemeWrappedContext: Bool = true
    var reportsScrollBoundary: Bool = true
    var tracksHorizontalTouchScroll: Bool = true
}

func resolveBrowserWebViewConfigSpec(darkTheme: Bool) -> BrowserWebViewConfigSpec {
    BrowserWebViewConfigSpec(darkTheme: darkTheme)
}

func shouldReportBrowserWebViewScrollBoundary(reachedTopOrBottom: Bool) -> Bool { reachedTopOrBottom }