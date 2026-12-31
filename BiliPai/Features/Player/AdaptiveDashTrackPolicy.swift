import Foundation

/// 上游 video/playback/policy/AdaptiveDashTrackPolicy.kt 的 Swift 对照：按画质模式/编码支持筛选视频轨、按同编码保留多码率并挑选音频轨。
struct AdaptiveDashVideoTrack: Equatable {
    let id: Int
    let codecs: String
    let bandwidth: Int
    let baseUrl: String
    let backupUrls: [String]

    init(id: Int, codecs: String = "", bandwidth: Int = 0, baseUrl: String = "", backupUrls: [String] = []) {
        self.id = id
        self.codecs = codecs
        self.bandwidth = bandwidth
        self.baseUrl = baseUrl
        self.backupUrls = backupUrls
    }

    var validUrl: String {
        let primary = baseUrl.trimmingCharacters(in: .whitespacesAndNewlines)
        if !primary.isEmpty { return primary }
        for backup in backupUrls {
            let trimmed = backup.trimmingCharacters(in: .whitespacesAndNewlines)
            if !trimmed.isEmpty { return trimmed }
        }
        return ""
    }
}

enum AdaptivePlaybackQualityMode: Equatable {
    case auto
    case locked(qualityId: Int)
}

struct AdaptiveDashTrackSet: Equatable {
    let videoTracks: [AdaptiveDashVideoTrack]
    let audioTracks: [AudioStreamTrack]
}

struct AdaptiveDashInput: Equatable {
    let videos: [AdaptiveDashVideoTrack]
    let audio: AudioDashStreams

    init(videos: [AdaptiveDashVideoTrack] = [], audio: AudioDashStreams = AudioDashStreams()) {
        self.videos = videos
        self.audio = audio
    }
}

private func adaptiveCodecAllowed(_ codecs: String, isHevcSupported: Bool, isAv1Supported: Bool, isDolbyVisionSupported: Bool) -> Bool {
    switch normalizeCodecFamilyKey(codecs) {
    case nil: return true
    case AVC_CODEC_KEY: return true
    case HEVC_CODEC_KEY: return isHevcSupported
    case AV1_CODEC_KEY: return isAv1Supported
    case DVH1_CODEC_KEY: return isDolbyVisionSupported
    default: return false
    }
}

private func selectBestAdaptiveVideo(_ videos: [AdaptiveDashVideoTrack], preferCodec: String, secondPreferCodec: String, isHevcSupported: Bool, isAv1Supported: Bool, isDolbyVisionSupported: Bool) -> AdaptiveDashVideoTrack? {
    let supported = videos.filter { adaptiveCodecAllowed($0.codecs, isHevcSupported: isHevcSupported, isAv1Supported: isAv1Supported, isDolbyVisionSupported: isDolbyVisionSupported) }
    if supported.isEmpty { return nil }
    let preferred = normalizeCodecFamilyKey(preferCodec)
    let second = normalizeCodecFamilyKey(secondPreferCodec)
    for codec in [preferred, second, AVC_CODEC_KEY] {
        guard let codec else { continue }
        let matching = supported.filter { normalizeCodecFamilyKey($0.codecs) == codec }
        if let best = matching.max(by: { $0.bandwidth < $1.bandwidth }) { return best }
    }
    return supported.max { $0.bandwidth < $1.bandwidth }
}

func standardAdaptiveDashAudioTracks(dash: AudioDashStreams) -> [AudioStreamTrack] {
    collectAudioStreamCandidates(dash: dash)
        .filter { $0.kind == .standard }
        .map { $0.track }
        .sorted { $0.bandwidth > $1.bandwidth }
}

func buildAdaptiveDashTrackSet(dash: AdaptiveDashInput, mode: AdaptivePlaybackQualityMode, autoQualityCap: Int, preferredAudioQuality: Int, preferredVideoCodec: String, secondaryVideoCodec: String, isHevcSupported: Bool, isAv1Supported: Bool, isDolbyVisionSupported: Bool = true, isDolbyAudioSupported: Bool = true) -> AdaptiveDashTrackSet {
    let supportedVideos = dash.videos.filter { video in
        !video.validUrl.isEmpty && adaptiveCodecAllowed(video.codecs, isHevcSupported: isHevcSupported, isAv1Supported: isAv1Supported, isDolbyVisionSupported: isDolbyVisionSupported)
    }
    let candidateVideos: [AdaptiveDashVideoTrack]
    switch mode {
    case .auto:
        let capped = supportedVideos.filter { $0.id <= autoQualityCap }
        candidateVideos = capped.isEmpty ? supportedVideos : capped
    case .locked(let qualityId):
        candidateVideos = supportedVideos.filter { $0.id == qualityId }
    }
    var codecSelectedVideos: [AdaptiveDashVideoTrack] = []
    let groupedByQuality = Dictionary(grouping: candidateVideos, by: { $0.id })
    for videosAtQuality in groupedByQuality.values {
        guard let selected = selectBestAdaptiveVideo(videosAtQuality, preferCodec: preferredVideoCodec, secondPreferCodec: secondaryVideoCodec, isHevcSupported: isHevcSupported, isAv1Supported: isAv1Supported, isDolbyVisionSupported: isDolbyVisionSupported) else { continue }
        if case .locked = mode {
            codecSelectedVideos.append(selected)
        } else {
            let selectedCodec = normalizeCodecFamilyKey(selected.codecs)
            codecSelectedVideos.append(contentsOf: videosAtQuality.filter { normalizeCodecFamilyKey($0.codecs) == selectedCodec })
        }
    }
    let sortedVideos = codecSelectedVideos.sorted { lhs, rhs in
        if lhs.id != rhs.id { return lhs.id > rhs.id }
        return lhs.bandwidth > rhs.bandwidth
    }
    let sortedAudios: [AudioStreamTrack]
    if preferredAudioQuality == AUDIO_QUALITY_AUTO {
        sortedAudios = standardAdaptiveDashAudioTracks(dash: dash.audio)
    } else {
        let decision = resolveAudioStreamSelection(dash: dash.audio, requestedAudioQuality: preferredAudioQuality, isDolbyAudioSupported: isDolbyAudioSupported)
        sortedAudios = decision.selected.map { [$0.track] } ?? []
    }
    return AdaptiveDashTrackSet(videoTracks: sortedVideos, audioTracks: sortedAudios)
}