import Foundation

/// 上游 download/FeedBatchDownload.kt 的 Swift 对照：信息流批量下载（仅 BV 开头、非番剧/图集且无剧集 id 的视频可批量；失败项标题/原因与报告结构）。
func supportsBatchVideoDownloadSpec(bvid: String, contentType: String, episodeId: Int64) -> Bool {
    bvid.lowercased().hasPrefix("bv") && contentType != "bangumi" && contentType != "picture" && episodeId <= 0
}

struct FeedDownloadVideoSpec: Equatable { var bvid: String; var title: String }
struct FeedDownloadFailureSpec: Equatable { var title: String; var reason: String }

struct FeedBatchDownloadReportSpec: Equatable {
    var queuedCount: Int
    var failedCount: Int
    var failures: [FeedDownloadFailureSpec]
    var hasCollectionInfo: Bool
}

func resolveFeedBatchDownloadReportSpec(queuedCount: Int, failures: [FeedDownloadFailureSpec], hasCollectionInfo: Bool) -> FeedBatchDownloadReportSpec {
    FeedBatchDownloadReportSpec(queuedCount: max(queuedCount, 0), failedCount: failures.count, failures: failures, hasCollectionInfo: hasCollectionInfo)
}