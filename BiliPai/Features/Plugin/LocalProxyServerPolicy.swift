import Foundation

/// 上游 cast/LocalProxyServer.kt 的 Swift 对照：投屏本地代理（默认端口 8901、局域网 IPv4 选取、/proxy?url= 编码、B 站域名白名单、UA/Referer 注入与 Range 支持）。
let LOCAL_PROXY_DEFAULT_PORT = 8901
let LOCAL_PROXY_ALLOWED_HOST_SUFFIXES = ["bilibili.com", "bilivideo.com", "bilivideo.cn", "akamaized.net"]

struct LocalProxyServerSpec: Equatable {
    var port: Int = LOCAL_PROXY_DEFAULT_PORT
    var lanIpv4: String?
    var urlAllowed: Bool
    var proxyUrl: String?
    var injectsUserAgentAndReferer: Bool = true
    var supportsRangeRequests: Bool = true
    var cachesBySha256: Bool = true
}

func isAllowedLocalProxyTarget(_ url: String) -> Bool {
    guard let components = URLComponents(string: url), let scheme = components.scheme?.lowercased(), scheme == "https" || scheme == "http", let host = components.host?.lowercased() else { return false }
    return LOCAL_PROXY_ALLOWED_HOST_SUFFIXES.contains { host == $0 || host.hasSuffix(".\($0)") }
}

func resolveLocalProxyServerSpec(port: Int, lanIpv4: String?, targetUrl: String) -> LocalProxyServerSpec {
    let allowed = isAllowedLocalProxyTarget(targetUrl)
    var proxyUrl: String? = nil
    if allowed, let ip = lanIpv4, !ip.isEmpty, let encoded = targetUrl.addingPercentEncoding(withAllowedCharacters: .urlQueryAllowed) {
        proxyUrl = "http://\(ip):\(port)/proxy?url=\(encoded)"
    }
    return LocalProxyServerSpec(port: port, lanIpv4: lanIpv4, urlAllowed: allowed, proxyUrl: proxyUrl)
}

func resolveLocalProxyCacheKey(_ url: String) -> String { url.lowercased() }