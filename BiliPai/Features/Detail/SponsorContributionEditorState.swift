import Foundation

/// 上游 SponsorContributionEditorState.kt 的 Swift 对照：赞助跳过片段编辑阶段/草稿字段/UI 状态/动作与时间码解析格式化。
enum SponsorContributionPhase: Equatable {
    case hidden, ready, review, previewing, submitting, success
}

struct SponsorSegmentDraft: Equatable {
    let startMs: Int64
    let endMs: Int64
    let category: String
    let actionType: String
}

struct SponsorContributionDraftFields: Equatable {
    let id: Int
    var start: String
    var end: String
    var category: String = "SPONSOR"
    var actionType: String = "SKIP"

    func validatedDraft(durationMs: Int64) -> SponsorSegmentDraft? {
        if durationMs <= 0 { return nil }
        if actionType == "FULL" { return SponsorSegmentDraft(startMs: 0, endMs: 0, category: category, actionType: actionType) }
        guard let startMs = parseSponsorContributionTime(start) else { return nil }
        let endMs: Int64
        if actionType == "POI" { endMs = startMs }
        else { guard let parsed = parseSponsorContributionTime(end) else { return nil }; endMs = parsed }
        if startMs < 0 || endMs > durationMs { return nil }
        if actionType != "POI" && endMs <= startMs { return nil }
        return SponsorSegmentDraft(startMs: startMs, endMs: endMs, category: category, actionType: actionType)
    }
}

struct SponsorContributionUiState: Equatable {
    var phase: SponsorContributionPhase = .hidden
    var drafts: [SponsorContributionDraftFields] = []
    var durationMs: Int64 = 0
    var serverBaseUrl: String = ""
    var savesLocally: Bool = true
    var sendsRemotely: Bool = false
    var message: String? = nil
    var remoteSyncFailed: Bool = false

    var showsMarkAction: Bool { phase == .ready }
    var showsReview: Bool { phase == .review || phase == .submitting || phase == .success }
}

enum SponsorContributionEditorAction: Equatable {
    case add
    case remove(id: Int)
    case setTime(id: Int, start: Bool, value: String)
    case setBoundary(id: Int, start: Bool, useCurrentPosition: Bool)
    case setCategory(id: Int, value: String)
    case setActionType(id: Int, value: String)
    case preview(id: Int)
}

func parseSponsorContributionTime(_ raw: String) -> Int64? {
    let trimmed = raw.trimmingCharacters(in: .whitespacesAndNewlines)
    let parts = trimmed.split(separator: ":", omittingEmptySubsequences: false).map(String.init)
    if parts.count < 1 || parts.count > 3 { return nil }
    if parts.contains(where: { $0.isEmpty || $0.count > 15 }) { return nil }
    let secondParts = parts.last!.split(separator: ".", omittingEmptySubsequences: false).map(String.init)
    if secondParts.count > 2 || secondParts[0].isEmpty { return nil }
    guard let secondsWhole = Int64(secondParts[0]), secondsWhole >= 0 else { return nil }
    var fracMs: Int64 = 0
    if secondParts.count == 2 {
        let frac = secondParts[1]
        if frac.count > 3 || frac.contains(where: { !$0.isNumber }) { return nil }
        if frac.count > 0 {
            let padded = frac + String(repeating: "0", count: 3 - frac.count)
            guard let parsed = Int64(padded) else { return nil }
            fracMs = parsed
        }
    }
    if parts.count > 1 && secondsWhole >= 60 { return nil }
    var wholeParts: [Int64] = []
    for part in parts.dropLast() {
        guard let value = Int64(part), value >= 0 else { return nil }
        wholeParts.append(value)
    }
    if wholeParts.count == 2 && wholeParts[1] >= 60 { return nil }
    var offsetSeconds: Int64 = 0
    for value in wholeParts { offsetSeconds = offsetSeconds * 60 + value }
    offsetSeconds *= 60
    let total = (offsetSeconds + secondsWhole) * 1000 + fracMs
    return total >= 0 ? total : nil
}

func formatSponsorContributionTime(positionMs: Int64) -> String {
    let safe = max(positionMs, 0)
    let minutes = safe / 60_000
    let seconds = (safe / 1_000) % 60
    let milliseconds = safe % 1_000
    return String(format: "%02d:%02d.%03d", Int(minutes), Int(seconds), Int(milliseconds))
}