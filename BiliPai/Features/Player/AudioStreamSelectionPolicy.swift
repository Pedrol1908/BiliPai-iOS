import Foundation

/// 上游 video/playback/audio/AudioStreamSelectionPolicy.kt 的 Swift 对照：
/// 音频流候选收集（标准/杜比/Hi-Res）、可用音质选项排序、按倍速兼容性回退选择与音质控件展示。
struct AudioDashStreams: Equatable {
    let audio: [AudioStreamTrack]
    let dolbyType: Int
    let dolbyAudio: [AudioStreamTrack]
    let flacAudio: AudioStreamTrack?

    init(audio: [AudioStreamTrack] = [], dolbyType: Int = 0, dolbyAudio: [AudioStreamTrack] = [], flacAudio: AudioStreamTrack? = nil) {
        self.audio = audio
        self.dolbyType = dolbyType
        self.dolbyAudio = dolbyAudio
        self.flacAudio = flacAudio
    }
}

private let PREMIUM_AUDIO_SPEED_COMPATIBILITY_THRESHOLD: Float = 1.5
private let DOLBY_AUDIO_QUALITY_ALTERNATE_ID = 30255

func resolveRequestedAudioQuality(defaultAudioQuality: Int, rememberedAudioQuality: Int) -> Int {
    let resolvedPreference = defaultAudioQuality == AUDIO_QUALITY_FOLLOW_LAST_SELECTED ? rememberedAudioQuality : defaultAudioQuality
    return normalizeAudioQualityPreference(resolvedPreference)
}

func normalizeAudioQualityPreference(_ preferenceId: Int) -> Int {
    (preferenceId > 0 || preferenceId == AUDIO_QUALITY_AUTO) ? preferenceId : AUDIO_QUALITY_AUTO
}

func isSpeedSensitivePremiumAudioQuality(_ audioQuality: Int) -> Bool {
    audioQuality == AUDIO_QUALITY_DOLBY || audioQuality == DOLBY_AUDIO_QUALITY_ALTERNATE_ID || audioQuality == AUDIO_QUALITY_HI_RES
}

/// 适配上游 AdaptiveDashTrackPolicy.kt 的倍速兼容判定：超过 1.5x 时杜比/Hi-Res 回退自动音质。
func resolveSpeedCompatibleAudioQualityPreference(requestedAudioQuality: Int, playbackSpeed: Float, speedThreshold: Float = PREMIUM_AUDIO_SPEED_COMPATIBILITY_THRESHOLD, requestedAudioKind: AudioStreamKind? = nil) -> Int {
    if playbackSpeed <= speedThreshold { return requestedAudioQuality }
    if isSpeedSensitivePremiumAudioQuality(requestedAudioQuality) || requestedAudioKind == .dolby || requestedAudioKind == .hiRes {
        return AUDIO_QUALITY_AUTO
    }
    return requestedAudioQuality
}

private func isDolbyAtmosCodec(_ codecs: String) -> Bool {
    let normalized = codecs.lowercased()
        .replacingOccurrences(of: "_", with: "-")
        .replacingOccurrences(of: " ", with: "")
    return normalized.contains("ec-3") || normalized.contains("e-ac-3") || normalized.contains("eac3") || normalized == "ec3"
}

private func audioKindOrder(_ kind: AudioStreamKind) -> Int {
    switch kind {
    case .hiRes: return 0
    case .dolby: return 1
    case .standard: return 2
    }
}

private struct AudioStreamDedupeKey: Hashable {
    let preferenceId: Int
    let kind: AudioStreamKind
    let url: String
}

func collectAudioStreamCandidates(dash: AudioDashStreams, isDolbyAudioSupported: Bool = true, isDolbyAudioSoftwareDecoded: Bool = false) -> [AudioStreamCandidate] {
    func candidate(_ track: AudioStreamTrack, sourceKind: AudioStreamKind = .standard) -> AudioStreamCandidate? {
        if track.id <= 0 || track.validUrl.isEmpty { return nil }
        let trimmedCodecs = track.codecs.trimmingCharacters(in: .whitespacesAndNewlines)
        let kind: AudioStreamKind
        if isDolbyAtmosCodec(track.codecs) {
            kind = .dolby
        } else if track.codecs.lowercased() == "flac" {
            kind = .hiRes
        } else if sourceKind == .hiRes {
            kind = .hiRes
        } else if trimmedCodecs.isEmpty && track.id == AUDIO_QUALITY_HI_RES {
            kind = .hiRes
        } else if trimmedCodecs.isEmpty && (track.id == AUDIO_QUALITY_DOLBY || track.id == DOLBY_AUDIO_QUALITY_ALTERNATE_ID) {
            kind = .dolby
        } else {
            kind = .standard
        }
        if kind == .dolby && !isDolbyAudioSupported { return nil }
        let softwareDecoded = kind == .dolby && isDolbyAudioSoftwareDecoded
        let label: String
        switch kind {
        case .hiRes:
            label = "Hi-Res 无损"
        case .dolby:
            label = softwareDecoded ? "杜比音频" : "杜比全景声"
        case .standard:
            switch track.id {
            case 30216: label = "64K"
            case 30232: label = "132K"
            case 30280: label = "192K"
            default: label = "\(track.id)"
            }
        }
        return AudioStreamCandidate(preferenceId: track.id, kind: kind, label: label, track: track, isSoftwareDecoded: softwareDecoded)
    }

    let standard = dash.audio.compactMap { candidate($0) }
    let dolby = dash.dolbyType > 0 ? dash.dolbyAudio.compactMap { candidate($0, sourceKind: .dolby) } : []
    let hiRes = dash.flacAudio.flatMap { candidate($0, sourceKind: .hiRes) }.map { [$0] } ?? []
    var seen = Set<AudioStreamDedupeKey>()
    var result: [AudioStreamCandidate] = []
    for item in hiRes + dolby + standard {
        let key = AudioStreamDedupeKey(preferenceId: item.preferenceId, kind: item.kind, url: item.track.validUrl)
        if seen.insert(key).inserted { result.append(item) }
    }
    return result
}

func buildAvailableAudioQualityOptions(candidates: [AudioStreamCandidate]) -> [AudioQualityOption] {
    if candidates.isEmpty { return [] }
    var bestByPreference: [Int: AudioStreamCandidate] = [:]
    for candidate in candidates {
        if let existing = bestByPreference[candidate.preferenceId] {
            if candidate.track.bandwidth > existing.track.bandwidth { bestByPreference[candidate.preferenceId] = candidate }
        } else {
            bestByPreference[candidate.preferenceId] = candidate
        }
    }
    let playableOptions = bestByPreference.values
        .sorted { lhs, rhs in
            let leftOrder = audioKindOrder(lhs.kind)
            let rightOrder = audioKindOrder(rhs.kind)
            if leftOrder != rightOrder { return leftOrder < rightOrder }
            return lhs.track.bandwidth > rhs.track.bandwidth
        }
        .map { candidate in
            AudioQualityOption(
                preferenceId: candidate.preferenceId,
                kind: candidate.kind,
                label: candidate.label,
                isHiRes: candidate.kind == .hiRes,
                isDolby: candidate.kind == .dolby,
                isSoftwareDecoded: candidate.isSoftwareDecoded,
                codecDescription: candidate.track.codecs
            )
        }
    let automaticOption = candidates.contains { $0.kind == .standard }
        ? [AudioQualityOption(preferenceId: AUDIO_QUALITY_AUTO, kind: nil, label: "自动")]
        : []
    return automaticOption + playableOptions
}

func resolveAudioStreamSelection(dash: AudioDashStreams, requestedAudioQuality: Int, playbackSpeed: Float = 1.0, isDolbyAudioSupported: Bool = true, isDolbyAudioSoftwareDecoded: Bool = false) -> AudioSelectionDecision {
    let candidates = collectAudioStreamCandidates(dash: dash, isDolbyAudioSupported: isDolbyAudioSupported, isDolbyAudioSoftwareDecoded: isDolbyAudioSoftwareDecoded)
    return resolveAudioStreamSelection(candidates: candidates, requestedAudioQuality: requestedAudioQuality, playbackSpeed: playbackSpeed)
}

func resolveAudioStreamSelection(candidates: [AudioStreamCandidate], requestedAudioQuality: Int, playbackSpeed: Float) -> AudioSelectionDecision {
    let normalizedRequestedAudioQuality = normalizeAudioQualityPreference(requestedAudioQuality)
    let availableOptions = buildAvailableAudioQualityOptions(candidates: candidates)
    if candidates.isEmpty {
        return AudioSelectionDecision(requestedPreferenceId: normalizedRequestedAudioQuality, effectivePreferenceId: AUDIO_QUALITY_AUTO, selected: nil, availableOptions: [], fallbackReason: .noPlayableAudio)
    }
    let requestedCandidate = candidates.filter { $0.preferenceId == normalizedRequestedAudioQuality }.max { $0.track.bandwidth < $1.track.bandwidth }
    let effectivePreference = resolveSpeedCompatibleAudioQualityPreference(requestedAudioQuality: normalizedRequestedAudioQuality, playbackSpeed: playbackSpeed, requestedAudioKind: requestedCandidate?.kind)
    let bestDolby = candidates.filter { $0.kind == .dolby }.max { $0.track.bandwidth < $1.track.bandwidth }
    let bestStandard = candidates.filter { $0.kind == .standard }.max { $0.track.bandwidth < $1.track.bandwidth }
    let exactSelection: AudioStreamCandidate?
    switch effectivePreference {
    case AUDIO_QUALITY_AUTO:
        exactSelection = bestStandard
    case AUDIO_QUALITY_DOLBY, DOLBY_AUDIO_QUALITY_ALTERNATE_ID:
        exactSelection = requestedCandidate ?? bestDolby
    default:
        exactSelection = requestedCandidate
    }
    let rankedPremiumFallback: AudioStreamCandidate?
    if exactSelection == nil && (effectivePreference == AUDIO_QUALITY_HI_RES || requestedCandidate?.kind == .hiRes) {
        rankedPremiumFallback = bestDolby
    } else {
        rankedPremiumFallback = nil
    }
    let selected = exactSelection ?? rankedPremiumFallback ?? bestStandard
    let fallbackReason: AudioFallbackReason?
    if selected == nil {
        fallbackReason = .noPlayableAudio
    } else if effectivePreference != normalizedRequestedAudioQuality {
        fallbackReason = .speedIncompatible
    } else if effectivePreference != AUDIO_QUALITY_AUTO && exactSelection == nil {
        fallbackReason = .requestedUnavailable
    } else {
        fallbackReason = nil
    }
    return AudioSelectionDecision(requestedPreferenceId: normalizedRequestedAudioQuality, effectivePreferenceId: effectivePreference, selected: selected, availableOptions: availableOptions, fallbackReason: fallbackReason)
}

func resolveAudioQualityControlPresentation(options: [AudioQualityOption], selectedAudioQuality: Int) -> AudioQualityControlPresentation {
    let selectedOption = options.first { $0.preferenceId == selectedAudioQuality }
    let label: String
    if selectedOption?.kind == .hiRes {
        label = "Hi-Res"
    } else if selectedOption?.kind == .dolby {
        label = selectedOption?.isSoftwareDecoded == true ? "杜比音频" : "杜比"
    } else {
        let optionLabel = selectedOption?.label.trimmingCharacters(in: .whitespacesAndNewlines) ?? ""
        label = optionLabel.isEmpty ? "音质" : optionLabel
    }
    let currentLabel: String?
    if let option = selectedOption, option.kind != nil, !option.label.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty {
        currentLabel = option.label
    } else {
        currentLabel = nil
    }
    return AudioQualityControlPresentation(label: label, showHiResBadge: selectedOption?.isHiRes == true, showDolbyBadge: selectedOption?.isDolby == true, currentLabel: currentLabel)
}