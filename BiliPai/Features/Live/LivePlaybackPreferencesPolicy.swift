import Foundation

/// 上游 LivePlaybackPreferencesPolicy.kt 的 Swift 对照：直播清晰度选项与自定义 CDN 主机解析。
struct LiveQualityOption: Equatable {
    let id: Int
    let label: String
}

enum LiveCDNHostError: Error, Equatable {
    case invalidScheme
    case hostOnly

    var message: String {
        switch self {
        case .invalidScheme: return "请输入有效的 HTTP 或 HTTPS 域名"
        case .hostOnly: return "只需填写域名及可选端口，不要填写路径、参数或账号"
        }
    }
}

enum LivePlaybackPreferencesPolicy {
    static let preferredQualityOptions: [LiveQualityOption] = [
        LiveQualityOption(id: 30000, label: "杜比"),
        LiveQualityOption(id: 25000, label: "4K 原画"),
        LiveQualityOption(id: 20000, label: "4K"),
        LiveQualityOption(id: 15000, label: "2K"),
        LiveQualityOption(id: 10000, label: "原画"),
        LiveQualityOption(id: 400, label: "蓝光"),
        LiveQualityOption(id: 250, label: "超清"),
        LiveQualityOption(id: 150, label: "高清"),
        LiveQualityOption(id: 80, label: "流畅")
    ]

    static func normalizeCDNHost(_ input: String) -> Result<String?, LiveCDNHostError> {
        let value = input.trimmingCharacters(in: .whitespacesAndNewlines)
        if value.isEmpty { return .success(nil) }
        let candidate = value.contains("://") ? value : "https://\(value)"
        guard let components = URLComponents(string: candidate),
              let scheme = components.scheme?.lowercased(),
              scheme == "http" || scheme == "https",
              let host = components.host, !host.isEmpty else { return .failure(.invalidScheme) }
        if components.user != nil || components.password != nil || !(components.path.isEmpty || components.path == "/") || components.query != nil || components.fragment != nil {
            return .failure(.hostOnly)
        }
        var normalized = URLComponents()
        normalized.scheme = scheme
        normalized.host = host
        normalized.port = components.port
        guard let result = normalized.url?.absoluteString else { return .failure(.invalidScheme) }
        return .success(result)
    }

    static func overrideCDNURL(source: String, preferredHost: String?) -> String {
        guard let original = URLComponents(string: source),
              let preferred = preferredHost.flatMap({ URLComponents(string: $0) }),
              let scheme = preferred.scheme, let host = preferred.host else { return source }
        var updated = original
        updated.scheme = scheme
        updated.host = host
        updated.port = preferred.port
        return updated.url?.absoluteString ?? source
    }
}
