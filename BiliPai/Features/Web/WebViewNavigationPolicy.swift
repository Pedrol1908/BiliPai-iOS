import Foundation

/// 上游 WebViewNavigationPolicy.kt 的 Swift 对照：WebView 导航判定（外链打开、站内放行、深链转网页）。
enum WebViewNavigationAction: Equatable {
    case allowWebLoad
    case block
    case loadInWebView(String)
    case openExternal(String)
}

enum WebViewNavigationPolicy {
    static func isBilibiliWebHost(_ rawHost: String?) -> Bool {
        guard let host = rawHost?.lowercased(), !host.isEmpty else { return false }
        return host == "bilibili.com" || host.hasSuffix(".bilibili.com")
    }

    static func requiresExternalOpen(_ raw: String) -> Bool {
        guard let components = URLComponents(string: raw.trimmingCharacters(in: .whitespacesAndNewlines)),
              let scheme = components.scheme?.lowercased(),
              scheme == "http" || scheme == "https",
              let host = components.host?.lowercased() else { return false }
        return !isBilibiliWebHost(host)
    }

    static func isCreatorWeeklyReportURL(_ raw: String) -> Bool {
        guard let components = URLComponents(string: raw.trimmingCharacters(in: .whitespacesAndNewlines)),
              components.host?.lowercased() == "member.bilibili.com",
              let scheme = components.scheme?.lowercased(),
              scheme == "https" || scheme == "http" else { return false }
        let segments = components.path.split(separator: "/").map(String.init)
        return segments.count >= 2 && (segments[0] == "york" || segments[0] == "upyk:hash") && segments[1] == "up-report-weekly"
    }

    static func isOfficialSpaceSubpageURL(_ raw: String) -> Bool {
        guard let components = URLComponents(string: raw.trimmingCharacters(in: .whitespacesAndNewlines)),
              components.host?.lowercased() == "space.bilibili.com" else { return false }
        let segments = components.path.split(separator: "/").map(String.init)
        guard segments.count > 1, let mid = Int64(segments[0]) else { return false }
        return mid > 0
    }

    static func isOfficialMusicDetailURL(_ raw: String) -> Bool {
        guard let components = URLComponents(string: raw.trimmingCharacters(in: .whitespacesAndNewlines)),
              components.host?.lowercased() == "music.bilibili.com" else { return false }
        return components.path.split(separator: "/").map(String.init).contains("music-detail")
    }

    static func convertDeepLinkToWebURL(_ raw: String) -> String? {
        let trimmed = raw.trimmingCharacters(in: .whitespacesAndNewlines)
        let lower = trimmed.lowercased()
        let withoutScheme: String
        if lower.hasPrefix("bilibili://") {
            withoutScheme = String(trimmed.dropFirst("bilibili://".count))
        } else if lower.hasPrefix("bili://") {
            withoutScheme = String(trimmed.dropFirst("bili://".count))
        } else {
            return nil
        }
        let pathOnly = withoutScheme.split(separator: "?", maxSplits: 1, omittingEmptySubsequences: false).first.map(String.init) ?? ""
        let segments = pathOnly.split(separator: "/").map(String.init)
        guard let host = segments.first else { return nil }
        switch host {
        case "video":
            guard segments.count > 1 else { return nil }
            let videoId = segments[1]
            if videoId.hasPrefix("BV") { return "https://m.bilibili.com/video/\(videoId)" }
            if let numeric = Int64(videoId), numeric > 10_000_000_000 { return nil }
            return "https://m.bilibili.com/video/av\(videoId)"
        case "space":
            guard segments.count > 1 else { return nil }
            return "https://space.bilibili.com/\(segments[1])"
        case "live":
            guard segments.count > 1 else { return nil }
            return "https://live.bilibili.com/\(segments[1])"
        case "bangumi":
            guard segments.count > 2, segments[1] == "season" else { return nil }
            return "https://m.bilibili.com/bangumi/play/ss\(segments[2])"
        default:
            return nil
        }
    }

    static func resolve(urlString: String, hasUserGesture: Bool) -> WebViewNavigationAction {
        let trimmed = urlString.trimmingCharacters(in: .whitespacesAndNewlines)
        if isCreatorWeeklyReportURL(trimmed) { return .allowWebLoad }
        if requiresExternalOpen(trimmed) { return .openExternal(trimmed) }
        if isOfficialMusicDetailURL(trimmed) || isOfficialSpaceSubpageURL(trimmed) { return .allowWebLoad }
        let lower = trimmed.lowercased()
        let isCustomScheme = lower.hasPrefix("bilibili://") || lower.hasPrefix("bili://")
        if isCustomScheme {
            guard hasUserGesture else { return .block }
            if let converted = convertDeepLinkToWebURL(trimmed) { return .loadInWebView(converted) }
            return .block
        }
        return .allowWebLoad
    }
}
