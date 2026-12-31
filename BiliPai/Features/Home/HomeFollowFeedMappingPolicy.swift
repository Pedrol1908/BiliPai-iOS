import Foundation

/// 上游 HomeFollowFeedMappingPolicy.kt 的 Swift 对照：关注流动态转视频条目映射条件。
enum HomeFollowFeedMappingPolicy {
    static func resolveDynamicArchiveAid(archiveAid: String, fallbackId: Int64) -> Int64 {
        guard let value = Int64(archiveAid.trimmingCharacters(in: .whitespacesAndNewlines)), value > 0 else { return fallbackId }
        return value
    }

    static func shouldIncludeHomeFollowDynamicInVideoFeed(archiveBvid: String) -> Bool {
        !archiveBvid.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty
    }
}