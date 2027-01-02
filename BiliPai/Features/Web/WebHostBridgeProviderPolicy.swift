import Foundation

/// 上游 web/WebHostBridgeProvider.kt 的 Swift 对照：Web 宿主 ContentProvider 契约（8 个调用/参数键、web-host 权限后缀、6 个 cookie 名白名单且省略空值、身份变更通知去重、会话与 cookie 一致性校验、窗口可见性 token 映射）。
let WEB_HOST_READ_REPORT = "read_report"
let WEB_HOST_CHECK_REPORT = "check_report"
let WEB_HOST_REPORT_MID = "report_mid"
let WEB_HOST_REPORT_GENERATION = "report_generation"
let WEB_HOST_READ_COOKIES = "read_cookies"
let WEB_HOST_SET_VISIBLE = "set_visible"
let WEB_HOST_TOKEN = "window_token"
let WEB_HOST_VISIBLE = "visible"
let WEB_HOST_AUTHORITY_SUFFIX = ".web-host"
let WEB_HOST_EXPOSED_COOKIE_NAMES: [String] = ["SESSDATA", "bili_jct", "DedeUserID", "DedeUserID__ckMd5", "buvid3", "buvid4"]

func shouldNotifyWebHostSessionChangeSpec(previousMid: Int64, previousGeneration: Int64, currentMid: Int64, currentGeneration: Int64) -> Bool {
    previousMid != currentMid || previousGeneration != currentGeneration
}

func buildWebHostCookiesResultSpec(cookies: [String: String], expectedMid: Int64, identityMid: Int64, currentIdentityMid: Int64, sessionData: String?) -> [String: String]? {
    let dedeUserId = Int64(cookies["DedeUserID"] ?? "")
    if identityMid != currentIdentityMid { return nil }
    if dedeUserId != expectedMid || (sessionData ?? "").trimmingCharacters(in: .whitespacesAndNewlines).isEmpty { return nil }
    var out: [String: String] = [:]
    for name in WEB_HOST_EXPOSED_COOKIE_NAMES {
        if let value = cookies[name], !value.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty { out[name] = value }
    }
    return out
}

func resolveWebHostVisibilityAfterUpdateSpec(wasVisible: Bool, nowVisible: Bool) -> Bool? {
    wasVisible != nowVisible ? nowVisible : nil
}

func resolveWebHostMethodSpec(method: String) -> String? {
    switch method {
    case WEB_HOST_READ_REPORT: return "READ_COOKIES_REPORT"
    case WEB_HOST_CHECK_REPORT: return "CHECK_REPORT"
    case WEB_HOST_READ_COOKIES: return "READ_COOKIES"
    case WEB_HOST_SET_VISIBLE: return "SET_VISIBLE"
    default: return nil
    }
}