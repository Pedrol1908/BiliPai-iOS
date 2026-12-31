import Foundation

/// 上游 VideoAspectRatioPreferenceMapper.kt 的 Swift 对照：全屏宽高比偏好与播放器宽高比互转。
enum FullscreenAspectRatio: String, CaseIterable {
    case fit, fill, ratio16_9, ratio4_3, stretch, fitWidth, fitHeight, original, scaleDown
}

enum VideoAspectRatio: String, CaseIterable {
    case fit, fill, ratio16_9, ratio4_3, stretch, fitWidth, fitHeight, original, scaleDown
}

enum VideoAspectRatioPreferenceMapper {
    static func toVideoAspectRatio(_ ratio: FullscreenAspectRatio) -> VideoAspectRatio { VideoAspectRatio(rawValue: ratio.rawValue) ?? .fit }
    static func toFullscreenAspectRatio(_ ratio: VideoAspectRatio) -> FullscreenAspectRatio { FullscreenAspectRatio(rawValue: ratio.rawValue) ?? .fit }
}