import Foundation

/// 上游 video/ui/overlay/BiliTvBufferingIndicator.kt 的 Swift 对照：缓冲指示器（缓冲中显示电视动画与网速文本、B/s 到 MB/s 格式化、缓冲结束消失）。
struct BiliTvBufferingIndicatorSpec: Equatable {
    var visible: Bool
    var speedText: String?
    var showsTvAnimation: Bool = true
    var usesLogoImage: Bool = true
}

func formatPlaybackNetworkSpeed(bytesPerSec: Int64) -> String {
    let b = max(bytesPerSec, 0)
    if b >= 1024 * 1024 { return String(format: "%.1f MB/s", Double(b) / Double(1024 * 1024)) }
    if b >= 1024 { return String(format: "%.1f KB/s", Double(b) / 1024) }
    return "\(b) B/s"
}

func resolveBiliTvBufferingIndicatorSpec(isBuffering: Bool, bytesPerSec: Int64) -> BiliTvBufferingIndicatorSpec {
    BiliTvBufferingIndicatorSpec(visible: isBuffering, speedText: isBuffering && bytesPerSec > 0 ? formatPlaybackNetworkSpeed(bytesPerSec: bytesPerSec) : nil)
}

func shouldHideBufferingIndicatorWhenPlaying() -> Bool { true }