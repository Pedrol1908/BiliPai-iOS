import Foundation

/// 上游 settings/CardTransitionMotionDialog.kt 的 Swift 对照：卡片转场动效对话框（7 个预设标签/描述键、6 种曲线键、4 种模糊节奏键与摘要格式 = 预设 + 时长ms + 弹簧/曲线）。
let CARD_TRANSITION_MOTION_SETTING_ID = "animation.card_transition_motion"

func cardTransitionMotionPresetLabelKeySpec(_ preset: String) -> String {
    switch preset {
    case "STANDARD": return "animation_card_transition_motion_preset_standard"
    case "ELEGANT": return "animation_card_transition_motion_preset_elegant"
    case "SNAPPY": return "animation_card_transition_motion_preset_snappy"
    case "FLUID": return "animation_card_transition_motion_preset_fluid"
    case "LIVELY": return "motion_lively"
    case "MINIMAL": return "motion_minimal"
    default: return "animation_card_transition_motion_preset_custom"
    }
}

func cardTransitionMotionPresetDescriptionKeySpec(_ preset: String) -> String {
    switch preset {
    case "STANDARD": return "animation_card_transition_motion_preset_standard_desc"
    case "ELEGANT": return "animation_card_transition_motion_preset_elegant_desc"
    case "SNAPPY": return "animation_card_transition_motion_preset_snappy_desc"
    case "FLUID": return "animation_card_transition_motion_preset_fluid_desc"
    case "LIVELY": return "motion_lively_desc"
    case "MINIMAL": return "motion_minimal_desc"
    default: return "animation_card_transition_motion_preset_custom_desc"
    }
}

func cardTransitionCurveLabelKeySpec(_ curve: String) -> String {
    switch curve {
    case "STANDARD": return "animation_card_transition_motion_curve_standard"
    case "ELEGANT": return "animation_card_transition_motion_curve_elegant"
    case "SNAPPY": return "animation_card_transition_motion_curve_snappy"
    case "FLUID": return "animation_card_transition_motion_curve_fluid"
    case "LINEAR": return "animation_card_transition_motion_curve_linear"
    default: return "animation_card_transition_motion_curve_bezier"
    }
}

func cardTransitionBlurRhythmLabelKeySpec(_ rhythm: String) -> String {
    switch rhythm {
    case "FOLLOW_PRESET": return "animation_card_transition_motion_blur_follow"
    case "GENTLE": return "animation_card_transition_motion_blur_gentle"
    case "TIGHT": return "animation_card_transition_motion_blur_tight"
    default: return "animation_card_transition_motion_blur_subtle"
    }
}

func formatCardTransitionMotionSummarySpec(presetLabel: String, durationMillis: Int, curveLabel: String, springEnabled: Bool, springLabel: String = "弹簧") -> String {
    "\(presetLabel) · \(durationMillis)ms · \(springEnabled ? springLabel : curveLabel)"
}