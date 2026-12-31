import Foundation

/// 上游 video/handoff/PlaybackHandoff.kt 的 Swift 对照：跨设备播放接力 V1 载荷、扩展字段编解码、回退 URL 与番剧会话登记表。
enum PlaybackHandoffPayload: Equatable {
    case video(bvid: String, cid: Int64, resumePositionMs: Int64, startAudio: Bool)
    case bangumi(seasonId: Int64, epId: Int64, resumePositionMs: Int64)

    var resumePositionMs: Int64 {
        switch self {
        case .video(_, _, let position, _): return position
        case .bangumi(_, _, let position): return position
        }
    }
}

enum PlaybackHandoffCodec {
    static let version = 1
    static let keyVersion = "bilipai.handoff.version"
    static let keyKind = "bilipai.handoff.kind"
    static let keyBvid = "bilipai.handoff.bvid"
    static let keyCid = "bilipai.handoff.cid"
    static let keySeasonId = "bilipai.handoff.season_id"
    static let keyEpId = "bilipai.handoff.ep_id"
    static let keyPositionMs = "bilipai.handoff.position_ms"
    static let keyStartAudio = "bilipai.handoff.start_audio"
    static let kindVideo = "video"
    static let kindBangumi = "bangumi"

    private static func isValidBvid(_ value: String) -> Bool {
        value.range(of: "^BV[0-9A-Za-z]{10}$", options: [.regularExpression, .caseInsensitive]) != nil
    }

    static func toExtras(_ payload: PlaybackHandoffPayload) -> [String: Any] {
        var extras: [String: Any] = [
            keyVersion: version,
            keyPositionMs: max(payload.resumePositionMs, 0)
        ]
        switch payload {
        case .video(let bvid, let cid, _, let startAudio):
            extras[keyKind] = kindVideo
            extras[keyBvid] = bvid
            extras[keyCid] = cid
            extras[keyStartAudio] = startAudio
        case .bangumi(let seasonId, let epId, _):
            extras[keyKind] = kindBangumi
            extras[keySeasonId] = seasonId
            extras[keyEpId] = epId
        }
        return extras
    }

    static func decode(version: Int, kind: String?, bvid: String?, cid: Int64, seasonId: Int64, epId: Int64, positionMs: Int64, startAudio: Bool) -> PlaybackHandoffPayload? {
        if version != Self.version { return nil }
        let safePositionMs = max(positionMs, 0)
        switch kind {
        case kindVideo:
            let safeBvid = bvid?.trimmingCharacters(in: .whitespacesAndNewlines) ?? ""
            if !isValidBvid(safeBvid) || cid <= 0 { return nil }
            return .video(bvid: safeBvid, cid: cid, resumePositionMs: safePositionMs, startAudio: startAudio)
        case kindBangumi:
            if seasonId <= 0 || epId <= 0 { return nil }
            return .bangumi(seasonId: seasonId, epId: epId, resumePositionMs: safePositionMs)
        default:
            return nil
        }
    }

    static func fromDictionary(_ dictionary: [String: Any]) -> PlaybackHandoffPayload? {
        decode(
            version: (dictionary[keyVersion] as? NSNumber)?.intValue ?? 0,
            kind: dictionary[keyKind] as? String,
            bvid: dictionary[keyBvid] as? String,
            cid: (dictionary[keyCid] as? NSNumber)?.int64Value ?? 0,
            seasonId: (dictionary[keySeasonId] as? NSNumber)?.int64Value ?? 0,
            epId: (dictionary[keyEpId] as? NSNumber)?.int64Value ?? 0,
            positionMs: (dictionary[keyPositionMs] as? NSNumber)?.int64Value ?? 0,
            startAudio: dictionary[keyStartAudio] as? Bool ?? false
        )
    }

    static func fallbackUrl(_ payload: PlaybackHandoffPayload) -> String {
        switch payload {
        case .video(let bvid, _, _, _): return "https://www.bilibili.com/video/\(bvid)"
        case .bangumi(_, let epId, _): return "https://www.bilibili.com/bangumi/play/ep\(epId)"
        }
    }
}

final class PlaybackHandoffRegistry {
    private struct BangumiSession {
        let seasonId: Int64
        let epId: Int64
        let positionProvider: () -> Int64
    }
    private var bangumiSession: BangumiSession?
    private var availabilityListener: (() -> Void)?

    func publishBangumi(seasonId: Int64, epId: Int64, positionProvider: @escaping () -> Int64) {
        if seasonId > 0 && epId > 0 {
            bangumiSession = BangumiSession(seasonId: seasonId, epId: epId, positionProvider: positionProvider)
        } else {
            bangumiSession = nil
        }
        availabilityListener?()
    }

    func clearBangumi(seasonId: Int64, epId: Int64) {
        guard let current = bangumiSession, current.seasonId == seasonId, current.epId == epId else { return }
        bangumiSession = nil
        availabilityListener?()
    }

    func currentBangumiPayload() -> PlaybackHandoffPayload? {
        guard let current = bangumiSession else { return nil }
        return .bangumi(seasonId: current.seasonId, epId: current.epId, resumePositionMs: max(current.positionProvider(), 0))
    }

    func setAvailabilityListener(_ listener: (() -> Void)?) {
        availabilityListener = listener
    }
}