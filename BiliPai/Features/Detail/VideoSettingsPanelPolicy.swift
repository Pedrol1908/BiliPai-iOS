import Foundation

/// 上游 video/ui/components/VideoSettingsPanel.kt 的 Swift 对照：播放器设置面板（编解码标签映射、4 文本角色与三套视觉规格：MIUIX 非玻璃/色调容器/默认）。
enum VideoSettingsPanelTextRoleSpec: String, Equatable {
    case title
    case body
    case option
    case diagnostic
}

struct VideoSettingsPanelVisualSpec: Equatable {
    let rowHorizontalPadding: Float
    let rowVerticalPadding: Float
    let rowMinHeight: Float
    let iconSize: Float
    let iconGap: Float
    let dividerHorizontalPadding: Float
    let dividerAlpha: Float
    let chipHeight: Float
    let chipCornerRadius: Float
    let chipHorizontalPadding: Float
    let chipSpacing: Float
}

func resolveVideoSettingsCodecLabelSpec(codec: String?, normalizedFamilyKey: String) -> String {
    switch normalizedFamilyKey {
    case "avc1": return "AVC (H.264)"
    case "hev1": return "HEVC (H.265)"
    case "av01": return "AV1"
    case "dvh1", "dvhe": return "Dolby Vision"
    default: return codec ?? "未知"
    }
}

func resolveVideoSettingsPanelVisualSpec(usesTonalContainerTreatment: Bool, useMiuixNonGlassPresentation: Bool, largeSpacingToken: Float = 16, mediumSpacingToken: Float = 12) -> VideoSettingsPanelVisualSpec {
    if useMiuixNonGlassPresentation {
        return VideoSettingsPanelVisualSpec(rowHorizontalPadding: largeSpacingToken, rowVerticalPadding: mediumSpacingToken, rowMinHeight: 56, iconSize: 20, iconGap: mediumSpacingToken, dividerHorizontalPadding: largeSpacingToken, dividerAlpha: 0.18, chipHeight: 36, chipCornerRadius: 10, chipHorizontalPadding: mediumSpacingToken, chipSpacing: 9)
    }
    if usesTonalContainerTreatment {
        return VideoSettingsPanelVisualSpec(rowHorizontalPadding: 16, rowVerticalPadding: 12, rowMinHeight: 56, iconSize: 20, iconGap: 12, dividerHorizontalPadding: 16, dividerAlpha: 0.18, chipHeight: 34, chipCornerRadius: 17, chipHorizontalPadding: 13, chipSpacing: 7)
    }
    return VideoSettingsPanelVisualSpec(rowHorizontalPadding: 16, rowVerticalPadding: 14, rowMinHeight: 52, iconSize: 24, iconGap: 16, dividerHorizontalPadding: 16, dividerAlpha: 0.5, chipHeight: 32, chipCornerRadius: 16, chipHorizontalPadding: 12, chipSpacing: 8)
}