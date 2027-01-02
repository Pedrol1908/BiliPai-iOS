import Foundation

/// 上游 settings/ui/SettingsComponents.kt 的 Swift 对照：设置组件（模糊强度三档 THIN/THICK/APPLE_DOCK、选项顺序轻度/中度/重度与三档副标题文案）。
struct BlurIntensityOptionSpec: Equatable {
    let value: String
    let label: String
}

let BLUR_INTENSITY_OPTIONS_SPEC: [BlurIntensityOptionSpec] = [
    BlurIntensityOptionSpec(value: "THIN", label: "轻度"),
    BlurIntensityOptionSpec(value: "THICK", label: "中度"),
    BlurIntensityOptionSpec(value: "APPLE_DOCK", label: "重度"),
]

func resolveBlurIntensitySubtitleSpec(_ intensity: String) -> String {
    switch intensity {
    case "THIN": return "轻微淡化背景，效果自然且更省性能（推荐）"
    case "APPLE_DOCK": return "大幅淡化背景，前景内容最突出"
    case "THICK": return "适度淡化背景，兼顾层次与可读性"
    default: return ""
    }
}

func resolveBlurIntensitySelectorTitleSpec() -> String {
    "模糊强度"
}