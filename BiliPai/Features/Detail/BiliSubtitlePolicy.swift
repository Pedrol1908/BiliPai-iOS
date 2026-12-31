import Foundation

/// 上游 video/subtitle/BiliSubtitlePolicy.kt 的 Swift 对照：字幕 URL 规范化/信任校验、轨道键、默认显示模式、文本定位与悬浮层挂载门控。
func normalizeBilibiliSubtitleUrl(_ raw: String) -> String {
    let trimmed = raw.trimmingCharacters(in: .whitespacesAndNewlines)
    if trimmed.isEmpty { return "" }
    if trimmed.hasPrefix("//") { return "https:" + trimmed }
    if trimmed.lowercased().hasPrefix("http://") { return "https://" + trimmed.dropFirst("http://".count) }
    return trimmed
}

func isTrustedBilibiliSubtitleUrl(_ raw: String) -> Bool {
    guard let url = URL(string: normalizeBilibiliSubtitleUrl(raw)),
          let scheme = url.scheme?.lowercased(), scheme == "https" || scheme == "http",
          let host = url.host?.lowercased() else { return false }
    return host == "bilibili.com" || host.hasSuffix(".bilibili.com") || host == "hdslb.com" || host.hasSuffix(".hdslb.com")
}

func isLikelyAiSubtitleTrack(languageCode: String?, title: String? = nil) -> Bool {
    let lang = (languageCode ?? "").lowercased()
    let name = (title ?? "").lowercased()
    if lang.contains("ai") || name.contains("ai") { return true }
    return name.contains("自动") || name.contains("机翻") || lang.contains("auto")
}

func buildSubtitleTrackKey(subtitleId: Int64, subtitleIdStr: String, languageCode: String?, subtitleUrl: String) -> String {
    let idStr = subtitleIdStr.trimmingCharacters(in: .whitespacesAndNewlines)
    if !idStr.isEmpty { return idStr }
    if subtitleId > 0 { return String(subtitleId) }
    let lang = languageCode?.trimmingCharacters(in: .whitespacesAndNewlines) ?? ""
    return "\(lang)|\(subtitleUrl)"
}

func normalizeSubtitleVerticalOffsetFraction(_ value: Float) -> Float {
    min(max(value, 0), 1)
}

func resolveDefaultSubtitleDisplayMode(hasPrimaryTrack: Bool, hasSecondaryTrack: Bool) -> SubtitleDisplayMode {
    if hasPrimaryTrack && hasSecondaryTrack { return .both }
    if hasPrimaryTrack { return .primary }
    if hasSecondaryTrack { return .secondary }
    return .off
}

func normalizeSubtitleDisplayMode(preferredMode: SubtitleDisplayMode, hasPrimaryTrack: Bool, hasSecondaryTrack: Bool) -> SubtitleDisplayMode {
    switch preferredMode {
    case .off: return .off
    case .primary: return hasPrimaryTrack ? .primary : (hasSecondaryTrack ? .secondary : .off)
    case .secondary: return hasSecondaryTrack ? .secondary : (hasPrimaryTrack ? .primary : .off)
    case .both:
        if hasPrimaryTrack && hasSecondaryTrack { return .both }
        if hasPrimaryTrack { return .primary }
        if hasSecondaryTrack { return .secondary }
        return .off
    }
}

func resolveSubtitleDisplayModePreference(previousSessionKey: String?, nextSessionKey: String, previousMode: SubtitleDisplayMode, nextInitialMode: SubtitleDisplayMode) -> SubtitleDisplayMode {
    previousSessionKey == nextSessionKey ? previousMode : nextInitialMode
}

func shouldRenderPrimarySubtitle(mode: SubtitleDisplayMode) -> Bool {
    mode == .primary || mode == .both
}

func shouldRenderSecondarySubtitle(mode: SubtitleDisplayMode) -> Bool {
    mode == .secondary || mode == .both
}

func resolveSubtitleTextAt(cues: [SubtitleCue], positionMs: Int64) -> String? {
    for cue in cues where positionMs >= cue.startMs && positionMs <= cue.endMs { return cue.content }
    return nil
}

func resolveSubtitleDisplayTextAt(cues: [SubtitleCue], positionMs: Int64) -> String? {
    guard let text = resolveSubtitleTextAt(cues: cues, positionMs: positionMs) else { return nil }
    return text.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty ? nil : text
}

func resolveSubtitlePositionPollingIdentity(bvid: String?, cid: Int64) -> String {
    let value = bvid?.trimmingCharacters(in: .whitespacesAndNewlines) ?? ""
    return "\(value):\(cid)"
}

func shouldKeepSubtitleOverlayMounted(overlayEnabled: Bool, isInPipMode: Bool, isAudioOnly: Bool, suppressOverlay: Bool) -> Bool {
    overlayEnabled && !isInPipMode && !isAudioOnly && !suppressOverlay
}

struct SubtitleControlAvailability: Equatable {
    let canShowPrimary: Bool
    let canShowSecondary: Bool
}

func resolveSubtitleControlAvailability(primaryTrackBound: Bool, secondaryTrackBound: Bool, primaryCueAvailable: Bool, secondaryCueAvailable: Bool) -> SubtitleControlAvailability {
    SubtitleControlAvailability(
        canShowPrimary: primaryTrackBound && primaryCueAvailable,
        canShowSecondary: secondaryTrackBound && secondaryCueAvailable
    )
}