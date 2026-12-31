import Foundation

/// 上游 DownloadTaskPresentationPolicy.kt 的 Swift 对照：剧集标签与标题重复时返回 nil。
enum DownloadTaskPresentationPolicy {
    static func resolveSecondaryText(episodeLabel: String?, title: String) -> String? {
        let label = (episodeLabel ?? "").trimmingCharacters(in: .whitespacesAndNewlines)
        guard !label.isEmpty else { return nil }
        let trimmedTitle = title.trimmingCharacters(in: .whitespacesAndNewlines)
        if trimmedTitle == label || trimmedTitle.hasSuffix(" - \(label)") || trimmedTitle.hasSuffix(" · \(label)") {
            return nil
        }
        return label
    }
}
