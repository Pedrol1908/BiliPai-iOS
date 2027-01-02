import Foundation

/// 上游 settings/SettingsAssistantMotionControls.kt 的 Swift 对照：动效与玻璃设置控件（11 个卡片转场键 + 10 个玻璃键，展开分组：卡片转场 14 项、液态玻璃 12 项，其余为空）。
let CARD_TRANSITION_MOTION_PRESET_ID = "animation.card_transition_motion.preset"
let CARD_TRANSITION_MOTION_CURVE_ID = "animation.card_transition_motion.curve"
let CARD_TRANSITION_MOTION_DURATION_ID = "animation.card_transition_motion.duration_ms"
let CARD_TRANSITION_MOTION_RETURN_RATIO_ID = "animation.card_transition_motion.return_ratio"
let CARD_TRANSITION_MOTION_BEZIER_ID = "animation.card_transition_motion.bezier"
let CARD_TRANSITION_MOTION_RETURN_BEZIER_ID = "animation.card_transition_motion.return_bezier"
let CARD_TRANSITION_MOTION_SPRING_ENABLED_ID = "animation.card_transition_motion.spring_enabled"
let CARD_TRANSITION_MOTION_SPRING_DAMPING_ID = "animation.card_transition_motion.spring_damping"
let CARD_TRANSITION_MOTION_SPRING_STIFFNESS_ID = "animation.card_transition_motion.spring_stiffness"
let CARD_TRANSITION_MOTION_BLUR_RHYTHM_ID = "animation.card_transition_motion.blur_rhythm"
let CARD_TRANSITION_MOTION_LARGE_SCREEN_ID = "animation.card_transition_motion.large_screen_scaling"
let GLASS_ADVANCED_PRESET_ID = "glass.advanced_preset"
let GLASS_PROGRESS_ID = "glass.progress"
let GLASS_READABILITY_MODE_ID = "glass.readability_mode"
let GLASS_PROGRESSIVE_BLUR_RADIUS_ID = "glass.progressive_blur_radius"
let GLASS_PROGRESSIVE_BLUR_EXTENT_ID = "glass.progressive_blur_extent"
let GLASS_PROGRESSIVE_BLUR_CURVE_ID = "glass.progressive_blur_curve"
let GLASS_CONTENT_READABILITY_ID = "glass.content_readability"
let GLASS_CHROMATIC_ABERRATION_ID = "glass.chromatic_aberration"
let GLASS_CONTENT_DISTORTION_ID = "glass.content_distortion"
let GLASS_FULL_EDGE_DRAG_DISPERSION_ID = "glass.full_edge_drag_dispersion"

let CARD_TRANSITION_MOTION_GROUP_IDS: [String] = [
    "animation.card_transition_enabled", "animation.card_transition_method", CARD_TRANSITION_MOTION_PRESET_ID, CARD_TRANSITION_MOTION_CURVE_ID,
    CARD_TRANSITION_MOTION_DURATION_ID, CARD_TRANSITION_MOTION_RETURN_RATIO_ID, CARD_TRANSITION_MOTION_BEZIER_ID, CARD_TRANSITION_MOTION_RETURN_BEZIER_ID,
    CARD_TRANSITION_MOTION_SPRING_ENABLED_ID, CARD_TRANSITION_MOTION_SPRING_DAMPING_ID, CARD_TRANSITION_MOTION_SPRING_STIFFNESS_ID,
    CARD_TRANSITION_MOTION_BLUR_RHYTHM_ID, CARD_TRANSITION_MOTION_LARGE_SCREEN_ID, "animation.video_free_drag_return_enabled",
]
let LIQUID_GLASS_GROUP_IDS: [String] = [
    "appearance.effective_liquid_glass_enabled", GLASS_ADVANCED_PRESET_ID, GLASS_PROGRESS_ID, GLASS_READABILITY_MODE_ID,
    "appearance.switch_thumb_mode", GLASS_PROGRESSIVE_BLUR_RADIUS_ID, GLASS_PROGRESSIVE_BLUR_EXTENT_ID, GLASS_PROGRESSIVE_BLUR_CURVE_ID,
    GLASS_CONTENT_READABILITY_ID, GLASS_CHROMATIC_ABERRATION_ID, GLASS_CONTENT_DISTORTION_ID, GLASS_FULL_EDGE_DRAG_DISPERSION_ID,
]

func resolveExpandableControlGroupIdsSpec(_ settingId: String) -> [String] {
    let trimmed = settingId.trimmingCharacters(in: .whitespacesAndNewlines)
    if trimmed == "animation.card_transition_motion" { return CARD_TRANSITION_MOTION_GROUP_IDS }
    if trimmed == "appearance.effective_liquid_glass_enabled" || trimmed == "appearance.liquid_glass_enabled" { return LIQUID_GLASS_GROUP_IDS }
    return []
}