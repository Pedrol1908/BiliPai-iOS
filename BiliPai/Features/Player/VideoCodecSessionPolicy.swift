import Foundation

/// 上游 video/viewmodel/VideoCodecSessionPolicy.kt 的 Swift 对照：编码族键归一化、会话级编码偏好/回退链与播放 URL 反查编码。
let AVC_CODEC_KEY = "avc1"
let AV1_CODEC_KEY = "av01"
let HEVC_CODEC_KEY = "hev1"
let DVH1_CODEC_KEY = "dvh1"

func normalizeCodecFamilyKey(_ codec: String?) -> String? {
    guard let trimmed = codec?.trimmingCharacters(in: .whitespacesAndNewlines).lowercased(), !trimmed.isEmpty else { return nil }
    if trimmed.hasPrefix("dvh1") || trimmed.hasPrefix("dvhe") { return DVH1_CODEC_KEY }
    if trimmed.hasPrefix("av01") { return AV1_CODEC_KEY }
    if trimmed.hasPrefix("avc") || trimmed.hasPrefix("h264") { return AVC_CODEC_KEY }
    if trimmed.hasPrefix("hev") || trimmed.hasPrefix("hvc") { return HEVC_CODEC_KEY }
    return trimmed.split(separator: ".", maxSplits: 1, omittingEmptySubsequences: false).first.map(String.init) ?? trimmed
}

func resolveEffectiveVideoCodecPreference(requestCodecOverride: String?, settingsCodecPreference: String, sessionBlockedCodecs: Set<String>) -> String {
    if let requestCodec = normalizeCodecFamilyKey(requestCodecOverride) { return requestCodec }
    let settingsCodec = normalizeCodecFamilyKey(settingsCodecPreference) ?? HEVC_CODEC_KEY
    if sessionBlockedCodecs.contains(AV1_CODEC_KEY) && settingsCodec == AV1_CODEC_KEY { return AVC_CODEC_KEY }
    return settingsCodec
}

func resolveEffectiveVideoSecondCodecPreference(requestCodecOverride: String?, settingsSecondCodecPreference: String) -> String {
    if normalizeCodecFamilyKey(requestCodecOverride) != nil { return AVC_CODEC_KEY }
    return normalizeCodecFamilyKey(settingsSecondCodecPreference) ?? AVC_CODEC_KEY
}

func resolveEffectiveAv1Support(deviceSupportsAv1: Bool, sessionBlockedCodecs: Set<String>) -> Bool {
    deviceSupportsAv1 && !sessionBlockedCodecs.contains(AV1_CODEC_KEY)
}

func resolveNextVideoCodecFallback(failedCodec: String?, secondaryCodecPreference: String, isHevcSupported: Bool, isAv1Supported: Bool) -> String? {
    let normalizedFailedCodec = normalizeCodecFamilyKey(failedCodec)
    var seen: Set<String> = []
    var candidates: [String] = []
    for raw in [secondaryCodecPreference, AVC_CODEC_KEY] {
        guard let normalized = normalizeCodecFamilyKey(raw), seen.insert(normalized).inserted else { continue }
        candidates.append(normalized)
    }
    return candidates.first { candidate in
        if candidate == normalizedFailedCodec { return false }
        switch candidate {
        case HEVC_CODEC_KEY: return isHevcSupported
        case AV1_CODEC_KEY: return isAv1Supported
        case AVC_CODEC_KEY: return true
        default: return false
        }
    }
}

struct CodecDashVideoTrack: Equatable {
    let codecs: String
    let baseUrl: String
    let backupUrls: [String]

    init(codecs: String = "", baseUrl: String = "", backupUrls: [String] = []) {
        self.codecs = codecs
        self.baseUrl = baseUrl
        self.backupUrls = backupUrls
    }

    var playbackUrls: [String] {
        var urls: [String] = []
        if !baseUrl.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty { urls.append(baseUrl) }
        urls.append(contentsOf: backupUrls.filter { !$0.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty })
        return urls
    }
}

private func codecPlaybackResourceIdentity(_ url: String) -> String? {
    guard let components = URLComponents(string: url) else { return nil }
    let path = components.percentEncodedPath
    if path.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty { return nil }
    if let query = components.percentEncodedQuery, !query.isEmpty { return "\(path)?\(query)" }
    return path
}

func resolvePlaybackVideoCodec(videoUrl: String, cachedDashVideos: [CodecDashVideoTrack]) -> String? {
    if videoUrl.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty { return nil }
    let selectedResource = codecPlaybackResourceIdentity(videoUrl)
    let selectedVideo = cachedDashVideos.first { video in
        video.playbackUrls.contains { candidateUrl in
            if candidateUrl == videoUrl { return true }
            if let selectedResource, codecPlaybackResourceIdentity(candidateUrl) == selectedResource { return true }
            return false
        }
    }
    return normalizeCodecFamilyKey(selectedVideo?.codecs)
}