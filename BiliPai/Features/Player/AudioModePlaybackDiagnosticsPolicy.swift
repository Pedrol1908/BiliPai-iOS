import Foundation

/// 上游 video/player/AudioModePlaybackDiagnostics.kt 的 Swift 对照：音频模式播放诊断格式与事件日志字段拼装。
struct AudioFormatSummary: Equatable {
    var sampleMimeType: String = ""
    var codecs: String = ""
    var sampleRate: Int = 0
    var channelCount: Int = 0

    var summary: String {
        "mime=\(sampleMimeType) codec=\(codecs) sampleRate=\(sampleRate) channels=\(channelCount)"
    }
}

struct AudioModeDiagnosticsSnapshot: Equatable {
    var currentPositionMs: Int64 = 0
    var totalBufferedDurationMs: Int64 = 0
    var playbackState: Int = 0
    var isPlaying: Bool = false
    var volume: Float = 1
    var speed: Float = 1
    var outputRoute: String = "unknown"
    var offload: Bool? = nil
}

struct AudioTrackConfigSummary: Equatable {
    var encoding: String = ""
    var sampleRate: Int = 0
    var bufferSizeBytes: Int = 0
    var offload: Bool = false
}

func formatAudioModeDiagnosticsLine(event: String, snapshot: AudioModeDiagnosticsSnapshot, details: String = "") -> String {
    let offloadText = snapshot.offload.map { $0 ? "true" : "false" } ?? "unknown"
    return "\(event) positionMs=\(snapshot.currentPositionMs) bufferedMs=\(snapshot.totalBufferedDurationMs) state=\(snapshot.playbackState) playing=\(snapshot.isPlaying ? "true" : "false") volume=\(snapshot.volume) speed=\(snapshot.speed) output=\(snapshot.outputRoute) offload=\(offloadText) \(details)"
}

func formatAudioTrackInitializedDetails(_ config: AudioTrackConfigSummary) -> String {
    "encoding=\(config.encoding) outputSampleRate=\(config.sampleRate) outputBufferBytes=\(config.bufferSizeBytes)"
}

func formatAudioUnderrunDetails(bufferSize: Int, bufferSizeMs: Int64, elapsedSinceLastFeedMs: Int64) -> String {
    "bufferBytes=\(bufferSize) bufferMs=\(bufferSizeMs) sinceLastFeedMs=\(elapsedSinceLastFeedMs)"
}

func formatAudioModeErrorEvent(_ error: Error) -> String {
    "error=\(String(describing: type(of: error)))"
}

/// 音频轨初始化后记录 offload 状态；释放后清空。
func updateOffloadState(previous: Bool?, event: String, config: AudioTrackConfigSummary? = nil) -> Bool? {
    if event == "audioTrackInitialized" { return config?.offload }
    if event == "audioTrackReleased" { return nil }
    return previous
}