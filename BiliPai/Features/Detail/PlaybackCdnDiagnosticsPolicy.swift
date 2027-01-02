import Foundation

/// 上游 video/ui/components/PlaybackCdnDiagnostics.kt 的 Swift 对照：播放 CDN 诊断（插件启用才显示；逐线路探测结果、刷新中防重入、失败保留上次结果；取消透传）。
struct PlaybackCdnDiagnosticsLine: Equatable {
    var host: String
    var latencyMillis: Int64?
    var success: Bool
}

struct PlaybackCdnDiagnosticsSpec: Equatable {
    var visible: Bool
    var refreshing: Bool
    var lines: [PlaybackCdnDiagnosticsLine]
    var errorMessage: String?
    var canRefresh: Bool
}

func resolvePlaybackCdnDiagnosticsSpec(pluginEnabled: Bool, refreshing: Bool, lines: [PlaybackCdnDiagnosticsLine], errorMessage: String?, hasCandidates: Bool) -> PlaybackCdnDiagnosticsSpec {
    let trimmedError = errorMessage?.trimmingCharacters(in: .whitespacesAndNewlines) ?? ""
    return PlaybackCdnDiagnosticsSpec(visible: pluginEnabled, refreshing: refreshing, lines: lines, errorMessage: trimmedError.isEmpty ? nil : trimmedError, canRefresh: pluginEnabled && !refreshing && hasCandidates)
}

func shouldRefreshPlaybackCdnDiagnostics(pluginEnabled: Bool, refreshing: Bool) -> Bool { pluginEnabled && !refreshing }
func shouldKeepPreviousPlaybackCdnLinesOnRefreshFailure() -> Bool { true }
func shouldPropagatePlaybackCdnDiagnosticsCancellation() -> Bool { true }