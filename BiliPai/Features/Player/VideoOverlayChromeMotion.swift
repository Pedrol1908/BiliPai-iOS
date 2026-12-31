import Foundation

/// 上游 VideoOverlayChromeMotion.kt 的 Swift 对照：播放器遮罩/控制栏/锁屏按钮共用动效时长。
struct VideoOverlayMotionSpec: Equatable { let durationMillis: Int }

enum VideoOverlayChromeMotion {
    static let overlayChromeFadeDurationMillis = 200
    static let overlayControlFadeDurationMillis = 200
    static func overlayChromeFadeSpec() -> VideoOverlayMotionSpec { VideoOverlayMotionSpec(durationMillis: overlayChromeFadeDurationMillis) }
    static func overlayControlFadeSpec() -> VideoOverlayMotionSpec { VideoOverlayMotionSpec(durationMillis: overlayControlFadeDurationMillis) }
    static func overlayControlSlideSpec() -> VideoOverlayMotionSpec { VideoOverlayMotionSpec(durationMillis: overlayControlFadeDurationMillis) }
}