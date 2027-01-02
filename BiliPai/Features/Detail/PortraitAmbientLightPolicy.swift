import Foundation

/// 上游 video/ambient/PortraitAmbientLight.kt 的 Swift 对照：竖屏/直播无外部采样宿主；玻璃可独立请求底图，不开启额外氛围光。
struct PortraitAmbientPresentationConfig: Equatable {
    var quality: Int = 0
    var width: Int = 0
    var height: Int = 0
    var enabled: Bool = false
    var firstFrameReady: Bool = false
    var hdr: Bool = false
    var anime4k: Bool = false
    var hasGlassFrame: Bool = false
}

func shouldCreateStandaloneAmbientPresentation(_ config: PortraitAmbientPresentationConfig) -> Bool {
    config.enabled || config.hasGlassFrame
}

/// 只有氛围光开启时才向调用方返回 presentation；仅玻璃请求底图时返回 nil。
func resolveReturnedStandaloneAmbientPresentation(_ config: PortraitAmbientPresentationConfig) -> Bool {
    config.enabled
}

func resolveStandaloneAmbientBindFlags(_ config: PortraitAmbientPresentationConfig) -> (foreground: Bool, excluded: Bool, transitioning: Bool, statusBar: Bool, allowGlow: Bool, diagnosticLogging: Bool) {
    (foreground: true, excluded: false, transitioning: false, statusBar: false, allowGlow: config.enabled, diagnosticLogging: false)
}