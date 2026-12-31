import Foundation

/// 上游 WebCookiePolicy.kt 的 Swift 对照：B 站网页 Cookie 注入与过期清理。
struct BilibiliWebCookieEntry: Equatable {
    let targetUrl: String
    let header: String
}

enum WebCookiePolicy {
    static let bilibiliWebCookieTarget = "https://www.bilibili.com"
    static let bilibiliWebCookieDomains = ["bilibili.com", "biligame.com"]

    static func resolveCookieTarget(domain: String) -> String? {
        guard !domain.isEmpty else { return nil }
        let invalid = domain.contains { ch in
            ch <= " " || ch == ";" || ch == "," || ch == "=" || ch == "/"
        }
        if invalid { return nil }
        return "https://www.\(domain)"
    }

    static func buildCookie(name: String, value: String, domain: String = bilibiliWebCookieDomains[0]) -> String? {
        guard !name.isEmpty, !value.isEmpty else { return nil }
        if name.contains(where: { $0 <= " " || $0 == ";" || $0 == "," || $0 == "=" }) { return nil }
        if value.contains(where: { $0 < " " || $0 == ";" }) { return nil }
        guard resolveCookieTarget(domain: domain) != nil else { return nil }
        return "\(name)=\(value); Domain=.\(domain); Path=/; Secure; SameSite=None"
    }

    static func buildExpiredCookie(name: String, domain: String = bilibiliWebCookieDomains[0]) -> String? {
        guard !name.isEmpty else { return nil }
        if name.contains(where: { $0 <= " " || $0 == ";" || $0 == "," || $0 == "=" }) { return nil }
        guard resolveCookieTarget(domain: domain) != nil else { return nil }
        return "\(name)=; Domain=.\(domain); Path=/; Secure; SameSite=None; Max-Age=0"
    }

    static func buildCookieEntries(cookies: [String: String?], loginCookieNames: Set<String>, domains: [String] = bilibiliWebCookieDomains) -> [BilibiliWebCookieEntry] {
        var entries: [BilibiliWebCookieEntry] = []
        for domain in domains {
            guard let targetUrl = resolveCookieTarget(domain: domain) else { continue }
            for (name, value) in cookies {
                guard let value else { continue }
                if let header = buildCookie(name: name, value: value, domain: domain) {
                    entries.append(BilibiliWebCookieEntry(targetUrl: targetUrl, header: header))
                }
            }
            for name in loginCookieNames {
                let value = cookies[name] ?? nil
                if value == nil || value?.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty == true {
                    if let header = buildExpiredCookie(name: name, domain: domain) {
                        entries.append(BilibiliWebCookieEntry(targetUrl: targetUrl, header: header))
                    }
                }
            }
        }
        return entries
    }

    static func shouldEnableThirdPartyCookiesForBilibiliPage(_ rawURL: String) -> Bool {
        guard let components = URLComponents(string: rawURL.trimmingCharacters(in: .whitespacesAndNewlines)),
              let scheme = components.scheme?.lowercased(),
              scheme == "http" || scheme == "https" else { return false }
        return WebViewNavigationPolicy.isBilibiliWebHost(components.host)
    }
}
