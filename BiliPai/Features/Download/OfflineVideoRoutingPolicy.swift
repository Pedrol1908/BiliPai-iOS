import Foundation

/// 上游 OfflineVideoRoutingPolicy.kt 的 Swift 对照：无网络时按 bvid/cid 选择离线任务。
enum OfflineVideoRoutingPolicy {
    static func resolveOfflineVideoNavigationTask(tasks: [DownloadRecord], bvid: String, cid: Int64, isNetworkAvailable: Bool) -> DownloadRecord? {
        if isNetworkAvailable { return nil }
        let playable = tasks
            .filter { $0.bvid == bvid && ($0.completed || $0.status == DownloadStatus.completed.rawValue) }
            .sorted { $0.createdAt > $1.createdAt }
        if playable.isEmpty { return nil }
        if cid > 0, let exact = playable.first(where: { Int64($0.cid) == cid }) {
            return exact
        }
        return playable.first
    }
}
