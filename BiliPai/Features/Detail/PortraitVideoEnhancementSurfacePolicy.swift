import Foundation

/// 上游 video/ui/components/PortraitVideoEnhancementSurface.kt 的 Swift 对照：竖屏视频增强输出会话（预期媒体 ID、首帧确认、GL 管线/原生输出截图门控与失败复位）。
struct PortraitVideoEnhancementSessionSpec: Equatable {
    var available: Bool
    var enabled: Bool
    var usePipeline: Bool
    var pipelineActive: Bool
    var hasRenderedOutputFrame: Bool
    var expectedMediaIds: [String]
    var frameLatencyMs: Int64
}

func matchesExpectedPortraitEnhancementMedia(mediaId: String?, expectedIds: [String]) -> Bool {
    guard let mediaId = mediaId, !mediaId.isEmpty else { return false }
    return expectedIds.contains(mediaId)
}

func shouldAcceptPortraitEnhancementFrame(mediaId: String, expectedIds: [String], renderTimeMs: Int64, mediaStartTimeMs: Int64) -> Bool {
    expectedIds.contains(mediaId) && renderTimeMs >= mediaStartTimeMs
}

func resolvePortraitVideoEnhancementSessionSpec(available: Bool, enabled: Bool, usePipeline: Bool, inputSurfaceReady: Bool, firstFrame: Bool, nativeFirstFrame: Bool, mediaId: String, expectedMediaIds: [String], renderTimeMs: Int64, mediaStartTimeMs: Int64) -> PortraitVideoEnhancementSessionSpec {
    let pipelineActive = usePipeline && inputSurfaceReady && enabled
    let accepted = shouldAcceptPortraitEnhancementFrame(mediaId: mediaId, expectedIds: expectedMediaIds, renderTimeMs: renderTimeMs, mediaStartTimeMs: mediaStartTimeMs)
    let rendered = pipelineActive ? firstFrame : nativeFirstFrame
    return PortraitVideoEnhancementSessionSpec(available: available, enabled: enabled, usePipeline: usePipeline, pipelineActive: pipelineActive, hasRenderedOutputFrame: accepted && rendered, expectedMediaIds: expectedMediaIds, frameLatencyMs: accepted ? max(renderTimeMs - mediaStartTimeMs, 0) : -1)
}

func canCapturePortraitEnhancementScreenshot(pipelineActive: Bool, hasRenderedOutputFrame: Bool, surfaceValid: Bool) -> Bool {
    pipelineActive ? (hasRenderedOutputFrame && surfaceValid) : true
}