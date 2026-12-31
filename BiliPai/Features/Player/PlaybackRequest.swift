import Foundation

/// 上游 PlaybackRequest.kt 的 Swift 对照：播放请求匹配在途请求、权益变更重试与进度 cid 解析。
struct PlaybackRequest: Equatable {
    let bvid: String
    var aid: Int64 = 0
    var cid: Int64 = 0
    var force: Bool = false
    var autoPlay: Bool? = nil
    var ignoreSavedProgress: Bool = false
    var audioLang: String? = nil
    var videoCodecOverride: String? = nil

    func matchesInFlight(_ other: PlaybackRequest, resolvedCid: Int64) -> Bool {
        if other.force { return false }
        if bvid != other.bvid || (bvid.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty && aid != other.aid) { return false }
        let cidMatches = cid == other.cid || other.cid <= 0 || (cid <= 0 && resolvedCid > 0 && resolvedCid == other.cid)
        return cidMatches && audioLang == other.audioLang && videoCodecOverride == other.videoCodecOverride && ignoreSavedProgress == other.ignoreSavedProgress
    }

    func retryAfterScopeChange(scopeChanged: Bool, sameSession: Bool, alreadyRetried: Bool, latestAutoPlay: Bool?) -> PlaybackRequest? {
        if !scopeChanged || !sameSession || alreadyRetried { return nil }
        var copy = self
        copy.force = true
        copy.autoPlay = latestAutoPlay ?? autoPlay
        return copy
    }

    func resolveProgressCid(currentBvid: String, currentCid: Int64, uiBvid: String?, uiCid: Int64) -> Int64 {
        if ignoreSavedProgress { return 0 }
        if cid > 0 { return cid }
        if currentBvid == bvid && currentCid > 0 { return currentCid }
        if uiBvid == bvid && uiCid > 0 { return uiCid }
        return 0
    }

    static func create(bvid: String, aid: Int64 = 0, cid: Int64 = 0, force: Bool = false, autoPlay: Bool? = nil, ignoreSavedProgress: Bool = false, audioLang: String? = nil, videoCodecOverride: String? = nil) -> PlaybackRequest {
        let trimmedAudio = audioLang?.trimmingCharacters(in: .whitespacesAndNewlines)
        let trimmedCodec = videoCodecOverride?.trimmingCharacters(in: .whitespacesAndNewlines)
        return PlaybackRequest(bvid: bvid, aid: aid, cid: cid, force: force, autoPlay: autoPlay, ignoreSavedProgress: ignoreSavedProgress, audioLang: (trimmedAudio?.isEmpty ?? true) ? nil : trimmedAudio, videoCodecOverride: (trimmedCodec?.isEmpty ?? true) ? nil : trimmedCodec)
    }
}