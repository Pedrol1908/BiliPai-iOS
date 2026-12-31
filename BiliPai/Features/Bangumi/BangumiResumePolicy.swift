import Foundation

/// 上游 BangumiResumePolicy.kt 的 Swift 对照：番剧集选择、续播位置与心跳上报条件。
let BANGUMI_HEARTBEAT_INTERVAL_MS: Int64 = 15_000

struct BangumiResumeEpisode: Equatable {
    var id: Int64 = 0
    var aid: Int64 = 0
}

struct BangumiResumeSection: Equatable {
    var episodes: [BangumiResumeEpisode]?
}

struct BangumiResumeProgress: Equatable {
    var lastEpId: Int64 = 0
    var lastTime: Int64 = 0
}

struct BangumiResumeUserStatus: Equatable {
    var progress: BangumiResumeProgress?
}

struct BangumiResumeDetail: Equatable {
    var episodes: [BangumiResumeEpisode]?
    var section: [BangumiResumeSection]?
    var userStatus: BangumiResumeUserStatus?
}

struct BangumiResumeTarget: Equatable {
    let epId: Int64
    let resumePositionMs: Int64
}

enum BangumiResumePolicy {
    static func bangumiAllEpisodes(_ detail: BangumiResumeDetail) -> [BangumiResumeEpisode] {
        (detail.episodes ?? []) + (detail.section ?? []).flatMap { $0.episodes ?? [] }
    }

    static func resolveBangumiCurrentEpisodeId(detail: BangumiResumeDetail, routeEpisodeId: Int64) -> Int64 {
        let episodes = bangumiAllEpisodes(detail)
        if routeEpisodeId > 0 && episodes.contains(where: { $0.id == routeEpisodeId }) { return routeEpisodeId }
        let lastEpisodeId = detail.userStatus?.progress?.lastEpId ?? 0
        if lastEpisodeId > 0 && episodes.contains(where: { $0.id == lastEpisodeId }) { return lastEpisodeId }
        if let first = (detail.episodes ?? []).first { return first.id }
        if let first = episodes.first { return first.id }
        return 0
    }

    static func resolveBangumiPlaybackEpisodes(detail: BangumiResumeDetail, episodeId: Int64) -> [BangumiResumeEpisode] {
        let main = detail.episodes ?? []
        if main.contains(where: { $0.id == episodeId }) { return main }
        return (detail.section ?? []).first(where: { section in (section.episodes ?? []).contains(where: { $0.id == episodeId }) })?.episodes ?? []
    }

    static func resolveBangumiAutoResumeTarget(detail: BangumiResumeDetail, routeEpId: Int64, autoResumeEnabled: Bool) -> BangumiResumeTarget? {
        if !autoResumeEnabled || routeEpId > 0 { return nil }
        guard let progress = detail.userStatus?.progress, progress.lastEpId > 0 else { return nil }
        let lastEpId = progress.lastEpId
        let episodes = bangumiAllEpisodes(detail)
        if !episodes.isEmpty && !episodes.contains(where: { $0.id == lastEpId }) { return nil }
        return BangumiResumeTarget(epId: lastEpId, resumePositionMs: resolveBangumiResumePositionMs(lastTimeSec: progress.lastTime))
    }

    static func resolveBangumiInitialEpisode(detail: BangumiResumeDetail, preferredAid: Int64, routeEpId: Int64, autoResumeEnabled: Bool) -> BangumiResumeTarget? {
        let episodes = bangumiAllEpisodes(detail)
        if episodes.isEmpty { return nil }
        func targetForEpisode(_ epId: Int64) -> BangumiResumeTarget {
            let progress = detail.userStatus?.progress
            let position = (autoResumeEnabled && progress?.lastEpId == epId) ? resolveBangumiResumePositionMs(lastTimeSec: progress?.lastTime ?? 0) : 0
            return BangumiResumeTarget(epId: epId, resumePositionMs: position)
        }
        if preferredAid > 0, let episode = episodes.first(where: { $0.aid == preferredAid }) { return targetForEpisode(episode.id) }
        if routeEpId > 0, let episode = episodes.first(where: { $0.id == routeEpId }) { return targetForEpisode(episode.id) }
        if let auto = resolveBangumiAutoResumeTarget(detail: detail, routeEpId: routeEpId, autoResumeEnabled: autoResumeEnabled) { return auto }
        if let first = episodes.first { return BangumiResumeTarget(epId: first.id, resumePositionMs: 0) }
        return nil
    }

    static func resolveBangumiResumePositionMs(lastTimeSec: Int64) -> Int64 {
        max(0, lastTimeSec) * 1000
    }

    static func resolveBangumiPlaybackStartPositionMs(routeResumePositionMs: Int64, savedEpisodePositionMs: Int64) -> Int64 {
        routeResumePositionMs > 0 ? routeResumePositionMs : max(0, savedEpisodePositionMs)
    }

    static func shouldSendBangumiPlaybackHeartbeat(isPlaying: Bool, bvid: String, cid: Int64, currentPositionMs: Int64, epid: Int64 = 0, sid: Int64 = 0) -> Bool {
        if !isPlaying { return false }
        let hasIdentity = !bvid.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty || (epid > 0 && sid > 0)
        return hasIdentity && cid > 0 && currentPositionMs >= 0
    }
}