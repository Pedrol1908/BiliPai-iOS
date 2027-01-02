import Foundation

/// 上游 video/util/VideoScreenshotUtils.kt 的 Swift 对照：视频截图工具（分辨率优先级 视频>表面>1x1、文件名时间戳与非法字符替换、保存失败处理与取消透传）。
func resolveScreenshotDimensions(videoWidth: Int, videoHeight: Int, surfaceWidth: Int, surfaceHeight: Int) -> (width: Int, height: Int) {
    if videoWidth > 0 && videoHeight > 0 { return (videoWidth, videoHeight) }
    if surfaceWidth > 0 && surfaceHeight > 0 { return (surfaceWidth, surfaceHeight) }
    return (1, 1)
}

func sanitizeScreenshotFileName(_ raw: String) -> String {
    let illegal = CharacterSet(charactersIn: "\\/:*?\"<>|").union(.controlCharacters)
    let cleaned = raw.components(separatedBy: illegal).joined()
    let trimmed = cleaned.trimmingCharacters(in: .whitespacesAndNewlines)
    return trimmed.isEmpty ? "video_screenshot" : trimmed
}

func resolveVideoScreenshotFileName(prefix: String, timestampMillis: Int64) -> String {
    let date = Date(timeIntervalSince1970: Double(timestampMillis) / 1000)
    let formatter = DateFormatter()
    formatter.dateFormat = "yyyyMMdd-HHmmss"
    formatter.locale = Locale(identifier: "en_US_POSIX")
    let name = "\(prefix.isEmpty ? "video" : prefix)_\(formatter.string(from: date)).png"
    return sanitizeScreenshotFileName(name)
}

func shouldPropagateVideoScreenshotCancellation() -> Bool { true }