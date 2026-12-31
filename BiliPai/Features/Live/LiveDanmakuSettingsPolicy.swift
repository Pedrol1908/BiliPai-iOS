import Foundation

/// 上游 LiveDanmakuSettingsPolicy.kt 的 Swift 对照：直播弹幕横竖屏/全屏样式选择与拖动预览。
struct LiveDanmakuStyleSettings: Equatable {
    var fontScale: Float = 1
    var displayArea: Float = 0.5
    var opacity: Float = 0.8
    var speed: Float = 1
    var fontWeight: Int = 5
    var strokeWidth: Float = 1
    var lineHeight: Float = 1.2
    var scrollDurationSeconds: Float = 8
    var staticDurationSeconds: Float = 4
}
enum LiveDanmakuStyleOption: String, CaseIterable { case normalFontScale, fullscreenFontScale, opacity, speed, displayArea, fontWeight, strokeWidth, lineHeight, scrollDuration, staticDuration, superChatWidth, superChatOpacity, superChatScale }

enum LiveDanmakuSettingsPolicy {
    static func resolveSettings(isLandscape: Bool, isFullscreen: Bool, normal: LiveDanmakuStyleSettings, fullscreen: LiveDanmakuStyleSettings) -> LiveDanmakuStyleSettings {
        var window = isLandscape ? fullscreen : normal
        let font = isFullscreen ? fullscreen : normal
        window.fontScale = font.fontScale
        return window
    }

    static func applyPreview(saved: LiveDanmakuStyleSettings, isFullscreen: Bool, preview: [LiveDanmakuStyleOption: Float]) -> LiveDanmakuStyleSettings {
        var result = saved
        let fontKey: LiveDanmakuStyleOption = isFullscreen ? .fullscreenFontScale : .normalFontScale
        result.fontScale = preview[fontKey] ?? saved.fontScale
        result.displayArea = preview[.displayArea] ?? saved.displayArea
        result.opacity = preview[.opacity] ?? saved.opacity
        result.speed = preview[.speed] ?? saved.speed
        if let weight = preview[.fontWeight] { result.fontWeight = Int(weight.rounded()) }
        result.strokeWidth = preview[.strokeWidth] ?? saved.strokeWidth
        result.lineHeight = preview[.lineHeight] ?? saved.lineHeight
        result.scrollDurationSeconds = preview[.scrollDuration] ?? saved.scrollDurationSeconds
        result.staticDurationSeconds = preview[.staticDuration] ?? saved.staticDurationSeconds
        return result
    }

    static func savedStyleValue(option: LiveDanmakuStyleOption, normal: LiveDanmakuStyleSettings, fullscreen: LiveDanmakuStyleSettings, isLandscape: Bool, superChatWidth: Int, superChatOpacity: Float = 1, superChatScale: Float = 1) -> Float {
        let window = isLandscape ? fullscreen : normal
        switch option {
        case .normalFontScale: return normal.fontScale
        case .fullscreenFontScale: return fullscreen.fontScale
        case .displayArea: return window.displayArea
        case .opacity: return window.opacity
        case .speed: return window.speed
        case .fontWeight: return Float(window.fontWeight)
        case .strokeWidth: return window.strokeWidth
        case .lineHeight: return window.lineHeight
        case .scrollDuration: return window.scrollDurationSeconds
        case .staticDuration: return window.staticDurationSeconds
        case .superChatWidth: return Float(superChatWidth)
        case .superChatOpacity: return superChatOpacity
        case .superChatScale: return superChatScale
        }
    }
}