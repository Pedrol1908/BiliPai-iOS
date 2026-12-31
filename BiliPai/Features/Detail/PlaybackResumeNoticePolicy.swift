import Foundation

/// 上游 PlaybackResumeNoticePolicy.kt 的 Swift 对照：续播位置提示、分P续播提示与条件解析。
struct PlaybackResumeNotice: Equatable { let requestToken: Int64; let bvid: String; let cid: Int64; let positionMs: Int64; var mediaKey: String { "\(bvid):\(cid)" } }
struct PartResumeNotice: Equatable { let requestToken: Int64; let bvid: String; let currentCid: Int64; let targetCid: Int64; let partIndex: Int; var partNumber: Int { partIndex + 1 }; var mediaKey: String { "\(bvid):\(targetCid)" } }

enum PlaybackResumeNoticePolicy {
    static func shouldAnnounceSavedPlaybackPosition(cachedPositionMs: Int64, startPositionMs: Int64, fallbackResumePositionMs: Int64, ignoreSavedProgress: Bool, skipPlayerPrepare: Bool) -> Bool {
        !ignoreSavedProgress && !skipPlayerPrepare && fallbackResumePositionMs <= 0 && cachedPositionMs >= 1000 && startPositionMs == cachedPositionMs
    }

    static func hasReachedSavedPlaybackPosition(targetPositionMs: Int64, currentPositionMs: Int64, playerReady: Bool) -> Bool {
        playerReady && targetPositionMs >= 1000 && currentPositionMs >= max(targetPositionMs - 1000, 0) && currentPositionMs <= targetPositionMs + 5000
    }

    private static func formatDuration(_ positionMs: Int64) -> String {
        let totalSeconds = max(positionMs, 0) / 1000
        let hours = totalSeconds / 3600; let minutes = (totalSeconds % 3600) / 60; let seconds = totalSeconds % 60
        return hours > 0 ? String(format: "%d:%02d:%02d", hours, minutes, seconds) : String(format: "%02d:%02d", minutes, seconds)
    }

    static func buildPlaybackResumeNoticeMessage(positionMs: Int64) -> String {
        "欢迎回来，已为您定位至 \(formatDuration(positionMs))"
    }

    static func buildPartResumeNoticeMessage(partNumber: Int) -> String {
        "上次看到第\(partNumber)P，点击跳转"
    }

    static func resolvePartResumeNotice(requestToken: Int64, bvid: String, currentCid: Int64, pageCids: [Int64], lastPlayCid: Int64, requestedCid: Int64, noticeEnabled: Bool) -> PartResumeNotice? {
        if !noticeEnabled { return nil }
        if lastPlayCid <= 0 || lastPlayCid == currentCid { return nil }
        if pageCids.count <= 1 { return nil }
        guard let index = pageCids.firstIndex(of: lastPlayCid) else { return nil }
        if requestedCid > 0 && requestedCid != currentCid { return nil }
        return PartResumeNotice(requestToken: requestToken, bvid: bvid, currentCid: currentCid, targetCid: lastPlayCid, partIndex: index)
    }
}