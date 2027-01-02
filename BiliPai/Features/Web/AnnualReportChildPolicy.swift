import Foundation

/// 上游 web/AnnualReportChild.kt 的 Swift 对照：年度报告子窗口配置（回信馆/同好/彩蛋 window.open 地址校验、禁文件/内容访问、仅 https 子帧放行）。
struct AnnualReportChildWindowState: Equatable {
    var javaScriptEnabled: Bool = true
    var domStorageEnabled: Bool = true
    var allowFileAccess: Bool = false
    var allowContentAccess: Bool = false
    var lastUrl: String? = nil
    var closed: Bool = false
}

func isAnnualReportChildUrl(_ url: String) -> Bool {
    let lower = url.lowercased()
    return lower.hasPrefix("https://www.bilibili.com/") || lower.hasPrefix("https://b23.tv/") || lower.hasPrefix("https://account.bilibili.com/") || lower.hasPrefix("https://space.bilibili.com/")
}

/// 主帧非白名单地址立即关闭并标记失败；子帧仅允许 https。
func shouldOverrideAnnualReportChildNavigation(url: String, isForMainFrame: Bool) -> (allow: Bool, closeWithFailure: Bool) {
    if !isForMainFrame { return (url.lowercased().hasPrefix("https://"), false) }
    if isAnnualReportChildUrl(url) { return (true, false) }
    return (false, true)
}

func shouldAcceptAnnualReportChildPageStarted(url: String?) -> Bool {
    guard let url = url else { return false }
    return url == "about:blank" || isAnnualReportChildUrl(url)
}

func shouldCallAnnualReportChildReady(onPageFinished url: String?) -> Bool {
    guard let url = url else { return false }
    return isAnnualReportChildUrl(url)
}