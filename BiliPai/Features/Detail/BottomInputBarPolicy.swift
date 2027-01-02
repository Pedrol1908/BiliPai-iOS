import Foundation

/// 上游 video/ui/components/BottomInputBar.kt 的 Swift 对照：视频评论输入栏（占位文字 4.5:1 对比度回退、底部内边距 12/84/112/60+边距+Small+inset、操作按钮需宽度 >=380dp 与 0.9/1.1 权重）。
let BOTTOM_INPUT_BAR_PLACEHOLDER_MIN_CONTRAST: Float = 4.5
let BOTTOM_INPUT_BAR_ACTIONS_MIN_WIDTH_DP = 380
let COMMENT_DOCK_REPLY_WEIGHT: Float = 0.9
let COMMENT_DOCK_ACTIONS_WEIGHT: Float = 1.1
let COMMENT_REPLY_BUTTON_MAX_HEIGHT_DP: Float = 60
let COMPACT_COMMENT_BUTTON_HEIGHT_DP: Float = 48

func calculateContrastRatioSpec(foreground: Float, background: Float) -> Float {
    let lighter = max(foreground, background)
    let darker = min(foreground, background)
    return (lighter + 0.05) / (darker + 0.05)
}

func resolveBottomInputBarPlaceholderTextColorSpec(inputContainerLuminance: Float, onSurfaceLuminance: Float, onSurfaceVariantLuminance: Float) -> String {
    let candidates: [(name: String, luminance: Float)] = [
        ("ON_SURFACE", onSurfaceLuminance),
        ("ON_SURFACE_VARIANT", onSurfaceVariantLuminance),
        (inputContainerLuminance < 0.5 ? "WHITE" : "BLACK", inputContainerLuminance < 0.5 ? 1.0 : 0.0),
    ]
    for candidate in candidates where calculateContrastRatioSpec(foreground: candidate.luminance, background: inputContainerLuminance) >= BOTTOM_INPUT_BAR_PLACEHOLDER_MIN_CONTRAST {
        return candidate.name
    }
    return "ON_SURFACE"
}

func resolveBottomInputBarContentBottomPaddingSpec(showBar: Bool, floatingLiquidGlass: Bool, showActionButtonsFallback: Bool, replyButtonBottomInsetDp: Float, compactCommentButton: Bool, spacingLargeDp: Float, spacingSmallDp: Float) -> Float {
    if !showBar { return showActionButtonsFallback ? 84 : 12 }
    if compactCommentButton { return COMPACT_COMMENT_BUTTON_HEIGHT_DP + spacingLargeDp + spacingSmallDp + replyButtonBottomInsetDp }
    if floatingLiquidGlass { return 112 }
    return COMMENT_REPLY_BUTTON_MAX_HEIGHT_DP + spacingLargeDp + spacingSmallDp + replyButtonBottomInsetDp
}

func shouldShowBottomInputBarActionButtons(showActionButtons: Bool, availableWidthDp: Int) -> Bool {
    showActionButtons && availableWidthDp >= BOTTOM_INPUT_BAR_ACTIONS_MIN_WIDTH_DP
}