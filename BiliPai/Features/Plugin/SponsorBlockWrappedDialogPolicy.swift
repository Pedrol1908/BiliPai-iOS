import Foundation

/// 上游 plugin/SponsorBlockWrappedDialog.kt 的 Swift 对照：空降助手年度总结（+500ms 四舍五入时长格式 d/h/m/s、BV/av 视频链接校验与状态枚举）。
func formatSponsorBlockWrappedDuration(ms: Int64) -> String {
    let totalSeconds = (max(ms, 0) + 500) / 1000
    if totalSeconds < 60 { return "\(totalSeconds)s" }
    let days = totalSeconds / 86400
    let hours = (totalSeconds % 86400) / 3600
    let minutes = (totalSeconds % 3600) / 60
    let seconds = totalSeconds % 60
    if days > 0 && hours > 0 { return "\(days)d \(hours)h" }
    if days > 0 { return "\(days)d" }
    if hours > 0 && minutes > 0 { return "\(hours)h \(minutes)m" }
    if hours > 0 { return "\(hours)h" }
    if minutes > 0 && seconds > 0 { return "\(minutes)m \(seconds)s" }
    return "\(minutes)m"
}

func sponsorBlockWrappedVideoUrl(videoId: String) -> String? {
    let pattern = "^(BV[0-9A-Za-z]{10}|av[0-9]+)$"
    guard videoId.range(of: pattern, options: .regularExpression) != nil else { return nil }
    return "https://www.bilibili.com/video/\(videoId)/"
}

enum SponsorBlockWrappedUiStateSpec: String, Equatable, CaseIterable {
    case loading = "LOADING"
    case invalidUserId = "INVALID_USER_ID"
    case unsupported = "UNSUPPORTED"
    case rateLimited = "RATE_LIMITED"
    case empty = "EMPTY"
    case content = "CONTENT"
}

func resolveSponsorBlockWrappedUiState(isLoading: Bool, userIdValid: Bool, supported: Bool, rateLimited: Bool, hasData: Bool) -> SponsorBlockWrappedUiStateSpec {
    if isLoading { return .loading }
    if !userIdValid { return .invalidUserId }
    if !supported { return .unsupported }
    if rateLimited { return .rateLimited }
    return hasData ? .content : .empty
}