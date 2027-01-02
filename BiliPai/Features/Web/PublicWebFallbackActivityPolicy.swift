import Foundation

/// 上游 web/PublicWebFallbackActivity.kt 的 Swift 对照：公开网页回退容器（仅 https 外链、进度条、复制链接、外部浏览器打开、返回与清缓存）。
struct PublicWebFallbackActivitySpec: Equatable {
    var url: String
    var urlAllowed: Bool
    var isLoading: Bool
    var progressFraction: Float
    var canCopyLink: Bool
    var canOpenExternal: Bool
    var clearsWebStorageOnExit: Bool = false
}

func isAllowedPublicWebFallbackUrl(_ url: String) -> Bool {
    guard let components = URLComponents(string: url), components.scheme?.lowercased() == "https", let host = components.host, !host.isEmpty else { return false }
    return true
}

func resolvePublicWebFallbackActivitySpec(url: String, isLoading: Bool, progress: Int) -> PublicWebFallbackActivitySpec {
    let allowed = isAllowedPublicWebFallbackUrl(url)
    return PublicWebFallbackActivitySpec(url: url, urlAllowed: allowed, isLoading: isLoading, progressFraction: min(max(Float(progress) / 100, 0), 1), canCopyLink: allowed, canOpenExternal: allowed)
}

func shouldConsumePublicWebBackNavigation(canGoBackInWebView: Bool) -> Bool { canGoBackInWebView }