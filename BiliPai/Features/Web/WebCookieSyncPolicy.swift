import Foundation

/// 上游 web/WebCookieSync.kt 的 Swift 对照：B 站登录 Cookie 同步策略（多 Profile WebView 选择、登录 Cookie 名称、目标 URL 与串行锁）。
let WEB_LOGIN_COOKIE_NAMES: [String] = ["SESSDATA", "bili_jct", "DedeUserID", "DedeUserID__ckMd5", "sid", "buvid3", "buvid4"]
let BILIBILI_WEB_COOKIE_TARGET = "https://www.bilibili.com"

enum WebCookieManagerSelection: String, Equatable {
    case profileCookieManager, sharedCookieManager
}

func resolveWebCookieManagerSelection(browserAvailable: Bool, multiProfileSupported: Bool) -> WebCookieManagerSelection {
    browserAvailable && multiProfileSupported ? .profileCookieManager : .sharedCookieManager
}

struct BilibiliWebCookieEntry: Equatable {
    var targetUrl: String
    var header: String
}

/// 从主账号 Cookie 映射中按登录 Cookie 名称构造写入条目（名称:值；跳过空值）。
func buildBilibiliWebCookieEntries(cookies: [String: String?], loginCookieNames: [String] = WEB_LOGIN_COOKIE_NAMES, targetUrl: String = BILIBILI_WEB_COOKIE_TARGET) -> [BilibiliWebCookieEntry] {
    var entries: [BilibiliWebCookieEntry] = []
    for name in loginCookieNames {
        guard let value = cookies[name] ?? nil, !value.isEmpty else { continue }
        entries.append(BilibiliWebCookieEntry(targetUrl: targetUrl, header: "\(name)=\(value)"))
    }
    return entries
}

func shouldAcceptWebCookiesForSync() -> Bool { true }

func shouldFlushCookiesAfterSync() -> Bool { true }