import Foundation

/// 上游 video/ui/section/VideoPlayerSectionOutputStage.kt 的 Swift 对照：播放器输出舞台参数判定（渲染管线/直连/内联绑定条件、片头封面保持、首帧与音频模式）。
struct VideoPlayerOutputStageSpec: Equatable {
    var usesTextureSurface: Bool
    var requiresHdrSurface: Bool
    var shouldUseAnime4kPipeline: Bool
    var shouldBindDirectPlayerView: Bool
    var shouldBindInlinePlayerView: Bool
    var forceCoverDuringReturnAnimation: Bool
    var liveBackPreview: Bool
    var isFirstFrameRendered: Bool
    var isAudioOnly: Bool
    var isInPipMode: Bool
}

func resolveVideoPlayerOutputStageSpec(useTextureSurface: Bool, requiresHdrSurface: Bool, shouldUseAnime4kPipeline: Bool, isAudioOnly: Bool, isInPipMode: Bool, isFullscreen: Bool, isPortraitFullscreen: Bool, hasCurrentOutputFrame: Bool, isPlayerSurfaceReady: Bool, forceCoverDuringReturnAnimation: Bool, liveBackPreview: Bool, isFirstFrameRendered: Bool) -> VideoPlayerOutputStageSpec {
    let bindDirect = !isAudioOnly && isPlayerSurfaceReady && !shouldUseAnime4kPipeline
    let bindInline = bindDirect && !isFullscreen && !isPortraitFullscreen && !isInPipMode
    return VideoPlayerOutputStageSpec(usesTextureSurface: useTextureSurface, requiresHdrSurface: requiresHdrSurface, shouldUseAnime4kPipeline: shouldUseAnime4kPipeline, shouldBindDirectPlayerView: bindDirect, shouldBindInlinePlayerView: bindInline, forceCoverDuringReturnAnimation: forceCoverDuringReturnAnimation && !hasCurrentOutputFrame, liveBackPreview: liveBackPreview, isFirstFrameRendered: isFirstFrameRendered, isAudioOnly: isAudioOnly, isInPipMode: isInPipMode)
}

func shouldShowVideoOutputCover(stage: VideoPlayerOutputStageSpec, keepCoverForManualStart: Bool) -> Bool {
    stage.forceCoverDuringReturnAnimation || keepCoverForManualStart || (!stage.isFirstFrameRendered && !stage.liveBackPreview)
}