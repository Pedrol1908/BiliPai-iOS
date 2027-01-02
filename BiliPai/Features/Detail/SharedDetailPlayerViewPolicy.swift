import Foundation

/// 上游 video/ui/section/SharedDetailPlayerView.kt 的 Swift 对照：详情内联与竖屏全屏交接帧（切换前同步捕获 TextureView 画面，新宿主真实首帧前垫底，不伪造首帧或跳过重绑）。
struct PortraitTransitionHandoffFrame: Equatable {
    var playerId: String
    var mediaId: String?
    var imageTag: String
    var capturedInFullscreen: Bool?
}

func resolvePortraitHandoffFrameVisible(frame: PortraitTransitionHandoffFrame?, activePlayerId: String, activeMediaId: String?, realFirstFrameRendered: Bool) -> Bool {
    guard let frame = frame else { return false }
    if realFirstFrameRendered { return false }
    return frame.playerId == activePlayerId && frame.mediaId == activeMediaId
}

func shouldSyncCaptureTransitionFrameBeforeHostSwitch() -> Bool { true }
func shouldFakeFirstFrameRenderedState() -> Bool { false }
func shouldSkipPlayerViewNormalRebinding() -> Bool { false }