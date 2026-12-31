import Foundation

/// 上游 InstantArticlePolicy.kt 的 Swift 对照：判断外链是否适合进入极简阅读/链接预览。
enum InstantArticlePolicy {
    private static let videoHosts = ["youtube.com", "youtu.be", "vimeo.com", "douyin.com", "kuaishou.com"]
    private static let interactiveHosts = ["sv.socpk.com", "wjx.cn", "wjx.top", "wenjuan.com", "wj.qq.com", "jinshuju.net", "forms.gle"]
    private static let resourceExtensions: Set<String> = [
        "mp4", "m4v", "mkv", "webm", "mov", "flv", "m3u8", "mpd", "mp3", "m4a", "aac", "flac", "wav", "ogg",
        "jpg", "jpeg", "png", "gif", "webp", "svg", "avif", "pdf", "epub", "apk", "zip", "rar", "7z",
        "xml", "rss", "atom", "json"
    ]
    private static let interactivePaths: Set<String> = ["login", "signin", "oauth", "authorize", "checkout", "payment", "cart"]
    private static let readerExcludedPaths: Set<String> = ["survey", "surveys", "form", "forms", "questionnaire", "poll", "vote"]

    private static func components(_ rawURL: String) -> URLComponents? {
        URLComponents(string: rawURL.trimmingCharacters(in: .whitespacesAndNewlines))
    }

    static func shouldAttemptLinkPreview(_ rawURL: String) -> Bool {
        guard let c = components(rawURL),
              let scheme = c.scheme?.lowercased(), scheme == "https" || scheme == "http",
              let host = c.host, !host.isEmpty,
              c.user == nil else { return false }
        guard WebViewNavigationPolicy.requiresExternalOpen(rawURL) else { return false }
        let path = (c.path).lowercased()
        let filename = path.split(separator: "/").last.map(String.init) ?? ""
        let ext = filename.contains(".") ? (filename.split(separator: ".").last.map(String.init) ?? "") : ""
        if resourceExtensions.contains(ext) { return false }
        let segments = path.split(separator: "/").map(String.init)
        return segments.allSatisfy { !interactivePaths.contains($0) }
    }

    static func shouldAttemptInstantArticle(_ rawURL: String) -> Bool {
        guard shouldAttemptLinkPreview(rawURL), let c = components(rawURL) else { return false }
        let host = (c.host ?? "").lowercased()
        if videoHosts.contains(where: { host == $0 || host.hasSuffix(".\($0)") }) { return false }
        if interactiveHosts.contains(where: { host == $0 || host.hasSuffix(".\($0)") }) { return false }
        let path = (c.path).lowercased()
        let segments = path.split(separator: "/").map(String.init)
        return segments.allSatisfy { !readerExcludedPaths.contains($0) }
    }
}
