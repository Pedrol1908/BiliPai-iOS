import Foundation

/// 上游 settings/SettingsNavigationContainerOrigin.kt 的 Swift 对照：设置导航容器形变源（点击时捕获源坐标与圆角，返回落地样式，壁纸背板可见时用透明表面）。
struct SettingsNavigationContainerOriginSpec: Equatable {
    var capturedOnClick: Bool = true
    var hasOriginBounds: Bool
    var landingStyle: String
    var wallpaperBackdropVisible: Bool
    var preferenceGroupPresentation: String
    var cornerRadiusDp: Float
}

func resolveSettingsNavigationContainerOriginSpec(originX: Float, originY: Float, originWidth: Float, originHeight: Float, landingStyle: String, wallpaperBackdropVisible: Bool, presentation: String) -> SettingsNavigationContainerOriginSpec {
    let valid = originWidth > 0 && originHeight > 0
    return SettingsNavigationContainerOriginSpec(hasOriginBounds: valid, landingStyle: landingStyle, wallpaperBackdropVisible: wallpaperBackdropVisible, preferenceGroupPresentation: presentation, cornerRadiusDp: wallpaperBackdropVisible ? 20 : 16)
}

func shouldReusePreviousSettingsContainerOriginForNewNavigation() -> Bool { false }
func shouldCaptureSettingsContainerOriginSynchronouslyOnClick() -> Bool { true }