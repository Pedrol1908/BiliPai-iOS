import Foundation

/// 上游 video/playback/audio/AudioStreamModels.kt 的 Swift 对照：音频流候选/音质选项/选择决策模型。
let AUDIO_QUALITY_FOLLOW_LAST_SELECTED = -2
let AUDIO_QUALITY_AUTO = -1
let AUDIO_QUALITY_DOLBY = 30250
let AUDIO_QUALITY_HI_RES = 30251

enum AudioStreamKind: String, Equatable, Hashable, CaseIterable {
    case standard, dolby, hiRes
}

enum AudioFallbackReason: String, Equatable {
    case requestedUnavailable, speedIncompatible, decoderError, noPlayableAudio
}

struct AudioStreamTrack: Equatable {
    let id: Int
    let bandwidth: Int
    let codecs: String
    let baseUrl: String
    let backupUrls: [String]

    init(id: Int, bandwidth: Int = 0, codecs: String = "", baseUrl: String = "", backupUrls: [String] = []) {
        self.id = id
        self.bandwidth = bandwidth
        self.codecs = codecs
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

struct AudioStreamCandidate: Equatable {
    let preferenceId: Int
    let kind: AudioStreamKind
    let label: String
    let track: AudioStreamTrack
    let isSoftwareDecoded: Bool

    init(preferenceId: Int, kind: AudioStreamKind, label: String, track: AudioStreamTrack, isSoftwareDecoded: Bool = false) {
        self.preferenceId = preferenceId
        self.kind = kind
        self.label = label
        self.track = track
        self.isSoftwareDecoded = isSoftwareDecoded
    }
}

struct AudioQualityOption: Equatable {
    let preferenceId: Int
    let kind: AudioStreamKind?
    let label: String
    let isHiRes: Bool
    let isDolby: Bool
    let isSoftwareDecoded: Bool
    let codecDescription: String

    init(preferenceId: Int, kind: AudioStreamKind?, label: String, isHiRes: Bool = false, isDolby: Bool = false, isSoftwareDecoded: Bool = false, codecDescription: String = "") {
        self.preferenceId = preferenceId
        self.kind = kind
        self.label = label
        self.isHiRes = isHiRes
        self.isDolby = isDolby
        self.isSoftwareDecoded = isSoftwareDecoded
        self.codecDescription = codecDescription
    }
}

struct AudioQualityControlPresentation: Equatable {
    let label: String
    let showHiResBadge: Bool
    let showDolbyBadge: Bool
    let currentLabel: String?

    init(label: String, showHiResBadge: Bool, showDolbyBadge: Bool, currentLabel: String? = nil) {
        self.label = label
        self.showHiResBadge = showHiResBadge
        self.showDolbyBadge = showDolbyBadge
        self.currentLabel = currentLabel
    }
}

struct AudioSelectionDecision: Equatable {
    let requestedPreferenceId: Int
    let effectivePreferenceId: Int
    let selected: AudioStreamCandidate?
    let availableOptions: [AudioQualityOption]
    let fallbackReason: AudioFallbackReason?

    var selectedPreferenceId: Int {
        selected?.track.id ?? AUDIO_QUALITY_AUTO
    }
}