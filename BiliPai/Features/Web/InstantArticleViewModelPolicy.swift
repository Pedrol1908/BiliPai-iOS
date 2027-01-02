import Foundation

/// 上游 web/InstantArticleViewModel.kt 的 Swift 对照：即时文章（5 种状态、同 URL 非强制不重载、正文块为空→不可用、原生重定向→页面跳转、自动回退浏览器取最终 URL/标题、HTTP 状态/超时/默认三类失败文案）。
enum InstantArticleUiStateSpec: Equatable {
    case loading
    case content(url: String, title: String, author: String, blocks: [String])
    case unavailable(message: String)
    case fallbackToBrowser(url: String, title: String)
    case nativeRedirect(url: String)
}

func shouldLoadInstantArticleSpec(force: Bool, requestedUrl: String?, url: String) -> Bool {
    force || requestedUrl != url
}

func resolveInstantArticleContentStateSpec(url: String, title: String, author: String, blocks: [String]) -> InstantArticleUiStateSpec {
    if blocks.isEmpty {
        return .unavailable(message: "已提取正文，但暂时无法转换为阅读内容")
    }
    return .content(url: url, title: title, author: author, blocks: blocks)
}

func resolveInstantArticleFailureStateSpec(isNativeRedirect: Bool, targetUrl: String?, autoFallbackToBrowser: Bool, isInteractiveWebPageUnavailable: Bool, finalUrl: String?, pageTitle: String?, isArticleHttpFailure: Bool, httpStatusCode: Int?, isInterruptedIO: Bool, originalUrl: String) -> InstantArticleUiStateSpec {
    if isNativeRedirect { return .nativeRedirect(url: targetUrl ?? "") }
    if autoFallbackToBrowser {
        let fallbackUrl = isInteractiveWebPageUnavailable ? (finalUrl ?? originalUrl) : originalUrl
        let fallbackTitle = isInteractiveWebPageUnavailable ? (pageTitle ?? "") : ""
        return .fallbackToBrowser(url: fallbackUrl, title: fallbackTitle)
    }
    if isArticleHttpFailure {
        return .unavailable(message: "原文请求失败（HTTP \(httpStatusCode ?? 0)）")
    }
    if isInterruptedIO { return .unavailable(message: "连接原文超时") }
    return .unavailable(message: "暂时无法获取原文")
}