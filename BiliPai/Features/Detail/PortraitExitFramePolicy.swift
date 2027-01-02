import Foundation

/// 上游 video/ui/section/PortraitExitFrame.kt 的 Swift 对照：竖屏退出帧交接（同详情会话仅交接一张 SDR 帧；取帧超时 84ms；失败不阻塞返回；按 bvid/cid 匹配预览）。
let PORTRAIT_EXIT_CAPTURE_TIMEOUT_MS: Int64 = 84

struct PortraitExitFramePreview: Equatable {
    var playerId: String
    var bvid: String
    var cid: Int64
    var frameTag: String
}

func shouldCapturePortraitExitFrame(alreadyCapturedInSession: Bool, isHdrContent: Bool) -> Bool {
    !alreadyCapturedInSession && !isHdrContent
}

func resolvePortraitExitFrameVisible(preview: PortraitExitFramePreview?, activeBvid: String, activeCid: Int64, activePlayerId: String, firstFrameRendered: Bool) -> Bool {
    guard let preview = preview, !firstFrameRendered else { return false }
    return preview.bvid == activeBvid && preview.cid == activeCid && preview.playerId == activePlayerId
}

func shouldBlockPortraitExitOnCaptureFailure() -> Bool { false }
func resolvePortraitExitCaptureTimeoutMs() -> Int64 { PORTRAIT_EXIT_CAPTURE_TIMEOUT_MS }