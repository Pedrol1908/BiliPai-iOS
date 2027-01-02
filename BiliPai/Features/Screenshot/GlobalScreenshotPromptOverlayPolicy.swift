import Foundation

/// 上游 screenshot/GlobalScreenshotPromptOverlay.kt 的 Swift 对照：全局截图提示浮层（截图产物的缩略图、分享/保存/关闭动作、自动消失、上下滑入淡出与安全区）。
struct GlobalScreenshotPromptOverlaySpec: Equatable {
    var visible: Bool
    var hasThumbnail: Bool
    var canShare: Bool
    var canSave: Bool
    var autoDismissMillis: Int64 = 4000
    var slidesVertically: Bool = true
    var appliesSafeDrawingInsets: Bool = true
}

func resolveGlobalScreenshotPromptOverlaySpec(captured: Bool, dismissed: Bool, hasBitmap: Bool, saveSucceeded: Bool) -> GlobalScreenshotPromptOverlaySpec {
    let visible = captured && !dismissed
    return GlobalScreenshotPromptOverlaySpec(visible: visible, hasThumbnail: visible && hasBitmap, canShare: visible && hasBitmap, canSave: visible && hasBitmap && !saveSucceeded)
}

func shouldAutoDismissScreenshotPrompt(elapsedMs: Int64, autoDismissMillis: Int64 = 4000) -> Bool { elapsedMs >= autoDismissMillis }