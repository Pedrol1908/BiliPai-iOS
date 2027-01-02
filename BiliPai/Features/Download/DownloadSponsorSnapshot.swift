import Foundation

/// 上游 DownloadSponsorSnapshot.kt 的 Swift 对照：下载任务空降片段缓存快照与可下载条件。
struct DownloadSponsorSnapshotSegment: Codable, Equatable {
    var start: Double? = nil
    var end: Double? = nil
    var category: String? = nil
}
struct DownloadSponsorSnapshot: Codable, Equatable {
    let serverBaseUrl: String
    let segments: [DownloadSponsorSnapshotSegment]
}

enum DownloadSponsorSnapshotPolicy {
    static func canDownloadSponsorSnapshot(bvid: String, cid: Int64, dataSourceIsLocalOnly: Bool, configServerBaseUrl: String, currentSnapshotBaseUrl: String?) -> Bool {
        !bvid.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty && cid > 0 && !dataSourceIsLocalOnly && currentSnapshotBaseUrl != configServerBaseUrl
    }
}