import Foundation

/// 上游 DownloadResumePolicy.kt 的 Swift 对照：断点续传计划解析。
struct ResumableDownloadPlan: Equatable {
    let append: Bool
    let rangeStartBytes: Int64
    let initialDownloadedBytes: Int64
    let totalBytes: Int64
    let alreadyComplete: Bool
}

enum DownloadResumePolicy {
    static func resolveResumableDownloadPlan(existingBytes: Int64, totalBytes: Int64, acceptsRanges: Bool) -> ResumableDownloadPlan {
        let safeExisting = max(existingBytes, 0)
        let safeTotal = max(totalBytes, 0)
        if safeTotal > 0 && safeExisting == safeTotal {
            return ResumableDownloadPlan(append: false, rangeStartBytes: safeTotal, initialDownloadedBytes: safeTotal, totalBytes: safeTotal, alreadyComplete: true)
        }
        if acceptsRanges && safeExisting > 0 && (safeTotal == 0 || safeExisting < safeTotal) {
            return ResumableDownloadPlan(append: true, rangeStartBytes: safeExisting, initialDownloadedBytes: safeExisting, totalBytes: safeTotal, alreadyComplete: false)
        }
        return ResumableDownloadPlan(append: false, rangeStartBytes: 0, initialDownloadedBytes: 0, totalBytes: safeTotal, alreadyComplete: false)
    }
}