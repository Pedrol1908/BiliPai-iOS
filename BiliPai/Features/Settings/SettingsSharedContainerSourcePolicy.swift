import Foundation

/// 上游 settings/SettingsSharedContainerSource.kt 的 Swift 对照：设置共享容器源（根坐标边界捕获、返回落地样式、同边界判定与会话键）。
struct SettingsSharedContainerSourceSpec: Equatable {
    var containerKey: String
    var widthPx: Float
    var heightPx: Float
    var landingStyle: String
    var usesSharedBounds: Bool
    var hasSourceBitmap: Bool
}

func resolveSettingsSharedContainerSourceSpec(containerKey: String, widthPx: Float, heightPx: Float, landingStyle: String, hasSourceBitmap: Bool) -> SettingsSharedContainerSourceSpec {
    let valid = widthPx > 0 && heightPx > 0 && !containerKey.isEmpty
    return SettingsSharedContainerSourceSpec(containerKey: containerKey, widthPx: max(widthPx, 0), heightPx: max(heightPx, 0), landingStyle: landingStyle, usesSharedBounds: valid, hasSourceBitmap: hasSourceBitmap)
}

func isSameSettingsSharedContainerBounds(sourceWidth: Float, sourceHeight: Float, targetWidth: Float, targetHeight: Float, tolerance: Float = 1) -> Bool {
    abs(sourceWidth - targetWidth) <= tolerance && abs(sourceHeight - targetHeight) <= tolerance
}

func shouldReleaseSettingsSharedContainerSourceOnReturnFinished() -> Bool { true }