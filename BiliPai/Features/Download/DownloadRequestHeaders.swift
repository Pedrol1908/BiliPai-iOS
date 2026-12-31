import Foundation

/// 上游 DownloadRequestHeaders.kt 的 Swift 对照：下载请求 UA / Referer / Cookie 组装。
enum DownloadRequestHeaders {
    static let userAgent = "Mozilla/5.0 (iPhone; CPU iPhone OS 17_0 like Mac OS X) AppleWebKit/605.1.15 (KHTML, like Gecko) Version/17.0 Mobile/15E148 Safari/604.1"
    static let defaultReferer = "https://www.bilibili.com"

    static func buildCookieHeader(vault: CredentialVault) -> String {
        let orderedKeys = ["SESSDATA", "bili_jct", "buvid3"]
        return orderedKeys.compactMap { key -> String? in
            guard let value = vault.cookies[key], !value.isEmpty else { return nil }
            return "\(key)=\(value)"
        }.joined(separator: "; ")
    }

    static func buildHeaders(vault: CredentialVault, referer: String = defaultReferer) -> [String: String] {
        var headers: [String: String] = [
            "User-Agent": userAgent,
            "Referer": referer
        ]
        let cookieHeader = buildCookieHeader(vault: vault)
        if !cookieHeader.isEmpty { headers["Cookie"] = cookieHeader }
        return headers
    }
}
