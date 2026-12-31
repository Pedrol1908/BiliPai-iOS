import Foundation

/// 上游 Anime4KFirstFrameFallbackPolicy.kt 的 Swift 对照：3 秒无首帧回退直出。
enum Anime4KFirstFrameFallbackPolicy {
    static let firstFrameFallbackTimeoutMs: Int64 = 3000
    static func shouldFallbackAnime4KBeforeFirstFrame(pipelineRequested: Bool, inputSurfaceReady: Bool, displayedFirstFrame: Bool, playWhenReady: Bool, mediaItemCount: Int, elapsedMs: Int64) -> Bool {
        pipelineRequested && inputSurfaceReady && !displayedFirstFrame && playWhenReady && mediaItemCount > 0 && elapsedMs >= firstFrameFallbackTimeoutMs
    }
}