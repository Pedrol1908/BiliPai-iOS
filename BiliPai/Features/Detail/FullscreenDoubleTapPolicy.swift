import Foundation

/// 上游 FullscreenDoubleTapPolicy.kt 的 Swift 对照：全屏双击快进/快退/暂停与提示事件。
enum FullscreenDoubleTapAction: Equatable { case seekBackward, togglePlayPause, seekForward }
struct FullscreenSeekFeedbackEvent: Equatable { let generation: Int64; let text: String; let forward: Bool }

enum FullscreenDoubleTapPolicy {
    static let playerStateBuffering = 2
    static let playerStateReady = 3

    static func resolveAction(relativeX: Float, doubleTapSeekEnabled: Bool, playWhenReady: Bool = true, isPlaying: Bool? = nil, playbackState: Int = playerStateReady) -> FullscreenDoubleTapAction {
        if !doubleTapSeekEnabled { return .togglePlayPause }
        let playing = isPlaying ?? playWhenReady
        let shouldRouteToSeek = playWhenReady && (playing || playbackState == playerStateBuffering)
        if !shouldRouteToSeek { return .togglePlayPause }
        if relativeX < 0.3 { return .seekBackward }
        if relativeX > 0.7 { return .seekForward }
        return .togglePlayPause
    }

    static func nextSeekFeedbackEvent(previousGeneration: Int64, deltaSeconds: Int) -> FullscreenSeekFeedbackEvent {
        let forward = deltaSeconds >= 0
        let prefix = forward ? "+" : "-"
        return FullscreenSeekFeedbackEvent(generation: previousGeneration + 1, text: "\(prefix)\(abs(deltaSeconds))s", forward: forward)
    }
}