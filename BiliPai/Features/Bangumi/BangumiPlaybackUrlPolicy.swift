import Foundation

/// 番剧播放分段（对应上游 Durl 的 url/backup_url 字段）。
struct BangumiDurlItem: Equatable {
    let url: String?
    let backupUrl: [String]?

    var validURL: String? {
        if let url, !url.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty { return url }
        return backupUrl?.first { !$0.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty }
    }
}

/// 上游 BangumiPlaybackUrlPolicy.kt 的 Swift 对照：收集可播放的分段 URL。
enum BangumiPlaybackUrlPolicy {
    static func collectPlayableDurlURLs(_ durlList: [BangumiDurlItem]?) -> [String] {
        guard let durlList, !durlList.isEmpty else { return [] }
        return durlList.compactMap { item in
            guard let url = item.validURL?.trimmingCharacters(in: .whitespacesAndNewlines), !url.isEmpty else { return nil }
            return url
        }
    }
}