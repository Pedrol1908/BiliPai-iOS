import Foundation

/// 上游 video/state/PlaybackNetworkDiagnostics.kt 的 Swift 对照：播放恢复时间线合并、请求 Range 分类与网络诊断报告生成。
struct PlaybackDiagnosticEvent: Equatable {
    let elapsedMs: Int64
    let message: String
}

enum PlaybackRequestRangeKind: String, Equatable {
    case open, bounded, other, none
}

func mergePlaybackRecoveryTimeline(recoverySteps: [PlaybackDiagnosticEvent], httpEvents: [PlaybackDiagnosticEvent]) -> [PlaybackDiagnosticEvent] {
    guard let start = recoverySteps.first?.elapsedMs else {
        return httpEvents.sorted { $0.elapsedMs < $1.elapsedMs }
    }
    let previousHttpFailure = httpEvents.filter { $0.elapsedMs < start }.max { $0.elapsedMs < $1.elapsedMs }
    let afterStart = httpEvents.filter { $0.elapsedMs >= start }
    var combined: [PlaybackDiagnosticEvent] = []
    if let previousHttpFailure { combined.append(previousHttpFailure) }
    combined.append(contentsOf: afterStart)
    combined.append(contentsOf: recoverySteps)
    return combined.sorted { $0.elapsedMs < $1.elapsedMs }
}

func resolvePlaybackRequestRange(header: String?, hasUnsetLength: Bool, position: Int64) -> PlaybackRequestRangeKind {
    if let header {
        if header.range(of: "^bytes=[0-9]+-$", options: [.regularExpression, .caseInsensitive]) != nil { return .open }
        if header.range(of: "^bytes=[0-9]+-[0-9]+$", options: [.regularExpression, .caseInsensitive]) != nil { return .bounded }
        return .other
    }
    if !hasUnsetLength { return .bounded }
    if position > 0 { return .open }
    return .none
}

func buildPlaybackNetworkReport(bvid: String, cid: Int64, quality: Int?, networkType: String, playerErrorCode: String?, refreshErrorCategory: String?, apiCode: Int? = nil, requests: [String], timeline: [PlaybackDiagnosticEvent] = [], appVersion: String = "", appVersionCode: String = "", apiTransportDescription: String? = nil, transportRecoveries: [String] = []) -> String {
    var lines: [String] = []
    lines.append("BiliPai Playback Network Diagnostics")
    lines.append("App: \(appVersion) (\(appVersionCode))")
    if bvid.range(of: "^BV[0-9A-Za-z]+$", options: .regularExpression) != nil { lines.append("BVID: \(bvid)") }
    if cid > 0 { lines.append("CID: \(cid)") }
    if let quality { lines.append("Quality: \(quality)") }
    lines.append("Network: \(networkType)")
    if let refreshErrorCategory {
        lines.append("Play URL refresh: \(refreshErrorCategory)")
        if let apiCode { lines.append("API code: \(apiCode)") }
    } else {
        lines.append("Play URL: issued")
    }
    if let playerErrorCode { lines.append("Player error: \(playerErrorCode)") }
    if let apiTransportDescription { lines.append("最近一次网页取流 (WBI): \(apiTransportDescription)") }
    for recovery in transportRecoveries { lines.append("最近一次媒体传输回退: \(recovery)") }
    lines.append(contentsOf: requests)
    if !timeline.isEmpty {
        lines.append("")
        lines.append("播放恢复时间线")
        let start = timeline[0].elapsedMs
        for event in timeline {
            lines.append("+\(event.elapsedMs - start) ms | \(event.message)")
        }
    }
    return lines.joined(separator: "\n").trimmingCharacters(in: .whitespacesAndNewlines)
}