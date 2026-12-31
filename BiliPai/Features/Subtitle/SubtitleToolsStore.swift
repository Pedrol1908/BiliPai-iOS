import Foundation

/// 上游 video/subtitle/SubtitleToolsStore.kt 的 Swift 对照：字幕工具外观归一化（钳制范围/默认值）与偏好读写。
enum SubtitlePlacement: String, CaseIterable, Equatable {
    case bottom = "bottom"
    case top = "top"

    var storedValue: String { rawValue }
    var label: String { self == .bottom ? "底部" : "顶部" }

    static func fromStored(_ value: String?) -> SubtitlePlacement {
        allCases.first { $0.storedValue == value } ?? .bottom
    }
}

struct SubtitleToolsAppearance: Equatable {
    var inlineFontScale: Float = 1.0
    var fullscreenFontScale: Float = 1.5
    var fontWeight: Int = 6
    var strokeWidth: Float = 2.0
    var horizontalPadding: Int = 24
    var bottomPadding: Int = 24
    var backgroundOpacity: Float = 0.67
    var textColor: Int = Int(0xFFFFFFFF)
    var strokeColor: Int = Int(0xFF000000)
    var fontFileName: String = ""
    var fontDisplayName: String = ""
    var placement: SubtitlePlacement = .bottom
}

func normalizeSubtitleToolsAppearance(_ value: SubtitleToolsAppearance) -> SubtitleToolsAppearance {
    var result = value
    result.inlineFontScale = value.inlineFontScale.isFinite ? min(max(value.inlineFontScale, 0.5), 2.5) : 1.0
    result.fullscreenFontScale = value.fullscreenFontScale.isFinite ? min(max(value.fullscreenFontScale, 0.5), 2.5) : 1.5
    result.fontWeight = min(max(value.fontWeight, 1), 9)
    result.strokeWidth = value.strokeWidth.isFinite ? min(max(value.strokeWidth, 0.0), 5.0) : 2.0
    result.horizontalPadding = min(max(value.horizontalPadding, 0), 100)
    result.bottomPadding = min(max(value.bottomPadding, 0), 200)
    result.backgroundOpacity = value.backgroundOpacity.isFinite ? min(max(value.backgroundOpacity, 0.0), 1.0) : 0.67
    return result
}

final class SubtitleToolsStore {
    static let shared = SubtitleToolsStore()

    private enum Key: String {
        case inline = "subtitle_tools_inline_scale"
        case fullscreen = "subtitle_tools_fullscreen_scale"
        case weight = "subtitle_tools_weight"
        case stroke = "subtitle_tools_stroke"
        case horizontal = "subtitle_tools_horizontal_padding"
        case bottom = "subtitle_tools_bottom_padding"
        case opacity = "subtitle_tools_background_opacity"
        case textColor = "subtitle_tools_text_color"
        case strokeColor = "subtitle_tools_stroke_color"
        case fontFile = "subtitle_tools_font_file"
        case fontName = "subtitle_tools_font_name"
        case placement = "subtitle_tools_placement"
    }

    private let defaults: UserDefaults

    init(defaults: UserDefaults = .standard) {
        self.defaults = defaults
    }

    func appearance() -> SubtitleToolsAppearance {
        SubtitleToolsAppearance(
            inlineFontScale: float(.inline, 1.0),
            fullscreenFontScale: float(.fullscreen, 1.5),
            fontWeight: int(.weight, 6),
            strokeWidth: float(.stroke, 2.0),
            horizontalPadding: int(.horizontal, 24),
            bottomPadding: int(.bottom, 24),
            backgroundOpacity: float(.opacity, 0.67),
            textColor: int(.textColor, Int(0xFFFFFFFF)),
            strokeColor: int(.strokeColor, Int(0xFF000000)),
            fontFileName: defaults.string(forKey: Key.fontFile.rawValue) ?? "",
            fontDisplayName: defaults.string(forKey: Key.fontName.rawValue) ?? "",
            placement: SubtitlePlacement.fromStored(defaults.string(forKey: Key.placement.rawValue))
        )
    }

    func setAppearance(_ appearance: SubtitleToolsAppearance) {
        let value = normalizeSubtitleToolsAppearance(appearance)
        defaults.set(value.inlineFontScale, forKey: Key.inline.rawValue)
        defaults.set(value.fullscreenFontScale, forKey: Key.fullscreen.rawValue)
        defaults.set(value.fontWeight, forKey: Key.weight.rawValue)
        defaults.set(value.strokeWidth, forKey: Key.stroke.rawValue)
        defaults.set(value.horizontalPadding, forKey: Key.horizontal.rawValue)
        defaults.set(value.bottomPadding, forKey: Key.bottom.rawValue)
        defaults.set(value.backgroundOpacity, forKey: Key.opacity.rawValue)
        defaults.set(value.textColor, forKey: Key.textColor.rawValue)
        defaults.set(value.strokeColor, forKey: Key.strokeColor.rawValue)
        defaults.set(value.fontFileName, forKey: Key.fontFile.rawValue)
        defaults.set(value.fontDisplayName, forKey: Key.fontName.rawValue)
        defaults.set(value.placement.storedValue, forKey: Key.placement.rawValue)
    }

    private func float(_ key: Key, _ fallback: Float) -> Float {
        guard defaults.object(forKey: key.rawValue) != nil else { return fallback }
        return defaults.float(forKey: key.rawValue)
    }

    private func int(_ key: Key, _ fallback: Int) -> Int {
        guard defaults.object(forKey: key.rawValue) != nil else { return fallback }
        return defaults.integer(forKey: key.rawValue)
    }
}