import Foundation

/// 上游 screenshot/AppScreenshotCapture.kt 的 Swift 对照：应用内截图保存（固定相册相对路径 Pictures/BiliPai/Screenshots、截图失败与保存失败区分、时间戳命名）。
let APP_SCREENSHOT_RELATIVE_PATH = "Pictures/BiliPai/Screenshots"
let APP_SCREENSHOT_MIME_TYPE = "image/png"

func resolveAppScreenshotFileName(timestampMs: Int64) -> String { "BiliPai_\(timestampMs).png" }

func resolveAppScreenshotCaptureOutcome(captureSucceeded: Bool, saveSucceeded: Bool, blocked: Bool) -> String {
    if blocked { return "BLOCKED" }
    if !captureSucceeded { return "CAPTURE_FAILED" }
    if !saveSucceeded { return "SAVE_FAILED" }
    return "SUCCESS"
}

struct AppScreenshotSaveSpec: Equatable {
    var relativePath: String = APP_SCREENSHOT_RELATIVE_PATH
    var mimeType: String = APP_SCREENSHOT_MIME_TYPE
    var fileName: String
    var includesWindowInsets: Bool = false
}

func resolveAppScreenshotSaveSpec(timestampMs: Int64) -> AppScreenshotSaveSpec {
    AppScreenshotSaveSpec(fileName: resolveAppScreenshotFileName(timestampMs: timestampMs))
}

func shouldMarkAppScreenshotPendingBeforeWrite() -> Bool { true }