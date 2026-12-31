import Foundation

/// 上游 DownloadTaskProgressPolicy.kt 的 Swift 对照：下载进度值清洗与百分比换算。
enum DownloadProgressPolicy {
    static func sanitize(_ progress: Double) -> Double {
        guard progress.isFinite else { return 0 }
        return min(max(progress, 0), 1)
    }

    static func percent(_ progress: Double) -> Int {
        Int((sanitize(progress) * 100).rounded(.down))
    }
}
