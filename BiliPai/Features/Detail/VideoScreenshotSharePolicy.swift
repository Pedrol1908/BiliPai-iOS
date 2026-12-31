import Foundation

/// 上游 video/ui/components/VideoScreenshotSharePrompt.kt 的 Swift 对照：截图进行中/待分享门控与保存后的回调/分享弹窗路由。
enum VideoScreenshotPostSaveRoute: Equatable {
    case failed
    case notifySaved
    case promptShare
}

func canStartVideoScreenshotCapture(capturing: Bool, hasPendingShareUri: Bool) -> Bool {
    !capturing && !hasPendingShareUri
}

func resolveVideoScreenshotPostSaveRoute(saved: Bool, hasScreenshotSavedCallback: Bool) -> VideoScreenshotPostSaveRoute {
    if !saved { return .failed }
    return hasScreenshotSavedCallback ? .notifySaved : .promptShare
}