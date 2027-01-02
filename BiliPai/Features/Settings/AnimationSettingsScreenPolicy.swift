import Foundation

/// 上游 settings/screen/AnimationSettingsScreen.kt 的 Swift 对照：动画设置页（设置项标题本地化映射表：ui 进入动画/折叠屏展开动效及强度/模式/诊断/全局拖拽反馈/触感反馈/触感纹理/文本点按复制/卡片入场/卡片转场/返回模糊/全屏侧滑返回/视频自由拖拽返回/分页滑动灵敏度/骨架呼吸/评论排序模糊/头部模糊/渐进顶栏模糊与渐隐/底栏模糊；高级模式标题 animation_glass_advanced_title 与常规 animation_effects_title；返回 common_back；折叠屏展开动效支持检测；详情链接按 Foldable/Glass/Touch 分类过滤；页面脚手架 externalContentHandlesTopPadding 与顶栏模糊 headerBlurEnabled；玻璃预览图选择器）。
let ANIMATION_SETTINGS_SCREEN_SPEC_UI_ENTRANCE_ENABLED_ID = "animation.ui_entrance_animation_enabled"
let ANIMATION_SETTINGS_SCREEN_SPEC_FOLDABLE_UNFOLD_ENABLED_ID = "animation.foldable_unfold_effect_enabled"
let ANIMATION_SETTINGS_SCREEN_SPEC_FOLDABLE_UNFOLD_INTENSITY_ID = "animation.foldable_unfold_effect_intensity"
let ANIMATION_SETTINGS_SCREEN_SPEC_FOLDABLE_UNFOLD_MODE_ID = "animation.foldable_unfold_effect_mode"
let ANIMATION_SETTINGS_SCREEN_SPEC_FOLDABLE_UNFOLD_DIAGNOSTICS_ID = "animation.foldable_unfold_effect_diagnostics"
let ANIMATION_SETTINGS_SCREEN_SPEC_DRAG_FEEDBACK_ID = "animation.global_drag_feedback_enabled"
let ANIMATION_SETTINGS_SCREEN_SPEC_HAPTIC_FEEDBACK_ID = "animation.haptic_feedback_enabled"
let ANIMATION_SETTINGS_SCREEN_SPEC_HAPTIC_TEXTURE_ID = "animation.haptic_texture"
let ANIMATION_SETTINGS_SCREEN_SPEC_TEXT_TAP_COPY_ID = "animation.global_text_tap_copy_enabled"
let ANIMATION_SETTINGS_SCREEN_SPEC_CARD_ANIMATION_ID = "animation.card_animation_enabled"
let ANIMATION_SETTINGS_SCREEN_SPEC_CARD_TRANSITION_ID = "animation.card_transition_enabled"
let ANIMATION_SETTINGS_SCREEN_SPEC_MIUIX_TRANSITION_BLUR_ID = "animation.app_navigation_settings.miuix_transition_blur_enabled"
let ANIMATION_SETTINGS_SCREEN_SPEC_FULLSCREEN_SWIPE_BACK_ID = "animation.full_screen_swipe_back_enabled"
let ANIMATION_SETTINGS_SCREEN_SPEC_VIDEO_FREE_DRAG_RETURN_ID = "animation.video_free_drag_return_enabled"
let ANIMATION_SETTINGS_SCREEN_SPEC_PAGER_SWIPE_SENSITIVITY_ID = "animation.pager_swipe_sensitivity"
let ANIMATION_SETTINGS_SCREEN_SPEC_SKELETON_BREATHING_ID = "animation.skeleton_breathing_enabled"
let ANIMATION_SETTINGS_SCREEN_SPEC_COMMENT_SORT_BLUR_ID = "animation.comment_sort_blur_enabled"
let ANIMATION_SETTINGS_SCREEN_SPEC_HEADER_BLUR_ID = "animation.header_blur_enabled"
let ANIMATION_SETTINGS_SCREEN_SPEC_PROGRESSIVE_TOP_BLUR_ID = "animation.progressive_top_blur_enabled"
let ANIMATION_SETTINGS_SCREEN_SPEC_PROGRESSIVE_TOP_FADE_ID = "animation.progressive_top_fade_enabled"
let ANIMATION_SETTINGS_SCREEN_SPEC_BOTTOM_BAR_BLUR_ID = "animation.bottom_bar_blur_enabled"

let ANIMATION_SETTINGS_SCREEN_SPEC_TITLE_KEY_BY_SETTING_ID: [String: String] = [
    ANIMATION_SETTINGS_SCREEN_SPEC_UI_ENTRANCE_ENABLED_ID: "animation_title_ui_entrance",
    ANIMATION_SETTINGS_SCREEN_SPEC_FOLDABLE_UNFOLD_ENABLED_ID: "animation_title_foldable_unfold",
    ANIMATION_SETTINGS_SCREEN_SPEC_FOLDABLE_UNFOLD_INTENSITY_ID: "animation_title_foldable_unfold_intensity",
    ANIMATION_SETTINGS_SCREEN_SPEC_FOLDABLE_UNFOLD_MODE_ID: "animation_title_foldable_unfold_mode",
    ANIMATION_SETTINGS_SCREEN_SPEC_FOLDABLE_UNFOLD_DIAGNOSTICS_ID: "animation_title_foldable_unfold_diagnostics",
    ANIMATION_SETTINGS_SCREEN_SPEC_DRAG_FEEDBACK_ID: "animation_title_drag_feedback",
    ANIMATION_SETTINGS_SCREEN_SPEC_HAPTIC_FEEDBACK_ID: "animation_title_haptic",
    ANIMATION_SETTINGS_SCREEN_SPEC_HAPTIC_TEXTURE_ID: "animation_title_haptic_texture",
    ANIMATION_SETTINGS_SCREEN_SPEC_TEXT_TAP_COPY_ID: "animation_title_tap_copy",
    ANIMATION_SETTINGS_SCREEN_SPEC_CARD_ANIMATION_ID: "animation_title_card_entrance",
    ANIMATION_SETTINGS_SCREEN_SPEC_CARD_TRANSITION_ID: "animation_title_card_transition",
    ANIMATION_SETTINGS_SCREEN_SPEC_MIUIX_TRANSITION_BLUR_ID: "animation_title_back_blur",
    ANIMATION_SETTINGS_SCREEN_SPEC_FULLSCREEN_SWIPE_BACK_ID: "animation_title_fullscreen_swipe_back",
    ANIMATION_SETTINGS_SCREEN_SPEC_VIDEO_FREE_DRAG_RETURN_ID: "animation_title_video_free_drag_return",
    ANIMATION_SETTINGS_SCREEN_SPEC_PAGER_SWIPE_SENSITIVITY_ID: "animation_title_pager_swipe_sensitivity",
    ANIMATION_SETTINGS_SCREEN_SPEC_SKELETON_BREATHING_ID: "animation_title_skeleton",
    ANIMATION_SETTINGS_SCREEN_SPEC_COMMENT_SORT_BLUR_ID: "animation_title_comment_sort_blur",
    ANIMATION_SETTINGS_SCREEN_SPEC_HEADER_BLUR_ID: "animation_title_header_blur",
    ANIMATION_SETTINGS_SCREEN_SPEC_PROGRESSIVE_TOP_BLUR_ID: "animation_title_progressive_blur",
    ANIMATION_SETTINGS_SCREEN_SPEC_PROGRESSIVE_TOP_FADE_ID: "animation_title_progressive_fade",
    ANIMATION_SETTINGS_SCREEN_SPEC_BOTTOM_BAR_BLUR_ID: "animation_title_bottom_bar_blur",
]

enum AnimationSettingsScreenSpecLinkCategory: String {
    case foldable = "Foldable"
    case glass = "Glass"
    case touch = "Touch"
    case other = "Other"
}

struct AnimationSettingsScreenSpecLink: Equatable {
    let id: String
    let category: AnimationSettingsScreenSpecLinkCategory
}

func resolveAnimationSettingsScreenSpecTitleKey(settingId: String, fallback: String) -> String {
    ANIMATION_SETTINGS_SCREEN_SPEC_TITLE_KEY_BY_SETTING_ID[settingId] ?? fallback
}

func resolveAnimationSettingsScreenSpecPageTitleKey(advancedOnly: Bool) -> String {
    advancedOnly ? "animation_glass_advanced_title" : "animation_effects_title"
}

func shouldShowAnimationSettingsScreenSpecLink(_ link: AnimationSettingsScreenSpecLink, foldableUnfoldSupported: Bool, liquidGlassSupported: Bool, hapticFeedbackEnabled: Bool) -> Bool {
    switch link.category {
    case .foldable: return foldableUnfoldSupported
    case .glass: return liquidGlassSupported
    case .touch: return hapticFeedbackEnabled
    case .other: return true
    }
}

func filterAnimationSettingsScreenSpecLinks(_ links: [AnimationSettingsScreenSpecLink], foldableUnfoldSupported: Bool, liquidGlassSupported: Bool, hapticFeedbackEnabled: Bool) -> [AnimationSettingsScreenSpecLink] {
    links.filter { shouldShowAnimationSettingsScreenSpecLink($0, foldableUnfoldSupported: foldableUnfoldSupported, liquidGlassSupported: liquidGlassSupported, hapticFeedbackEnabled: hapticFeedbackEnabled) }
}

func resolveAnimationSettingsScreenSpecFixedLink(links: [AnimationSettingsScreenSpecLink], advancedOnly: Bool) -> AnimationSettingsScreenSpecLink? {
    guard advancedOnly else { return nil }
    return links.first { $0.category == .glass }
}

func resolveAnimationSettingsScreenSpecTopBarBlurEnabled(headerBlurEnabled: Bool, reduceMotion: Bool) -> Bool {
    headerBlurEnabled && !reduceMotion
}