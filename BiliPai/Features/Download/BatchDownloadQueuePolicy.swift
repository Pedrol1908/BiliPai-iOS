import Foundation

/// 上游 BatchDownloadQueuePolicy.kt 的 Swift 对照：批量入队结果汇总文案。
struct BatchDownloadQueueResult: Equatable {
    let addedCount: Int
    let skippedExistingCount: Int
    let failedCount: Int
}

enum BatchDownloadQueuePolicy {
    static func summarize(_ result: BatchDownloadQueueResult) -> String {
        var segments: [String] = []
        if result.addedCount > 0 { segments.append("已加入 \(result.addedCount) 个任务") }
        if result.skippedExistingCount > 0 { segments.append("\(result.skippedExistingCount) 个已存在") }
        if result.failedCount > 0 { segments.append("\(result.failedCount) 个失败") }
        return segments.isEmpty ? "未加入任何任务" : segments.joined(separator: "，")
    }
}
