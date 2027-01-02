import Foundation

/// 上游 video/ui/components/VideoActionFeedbackHost.kt 的 Swift 对照：操作反馈提示宿主（3 锚点对齐、强调/普通两套 24·20 / 14·12 / 160·120 / 320·280 尺寸与 0.62/0.46 底透明度、SemiBold/Medium、0.92 入场/0.96 出场缩放、0.98 文字 alpha、外边距 20·16 与侧边 ≥20）。
struct VideoActionFeedbackMetricsSpec: Equatable {
    let alignment: String
    let horizontalPaddingDp: Float
    let verticalPaddingDp: Float
    let minWidthDp: Float
    let maxWidthDp: Float
    let backgroundAlpha: Float
    let fontWeight: String
    let enterInitialScale: Float
    let exitTargetScale: Float
    let textAlpha: Float
    let outerStartPaddingDp: Float
    let outerTopPaddingDp: Float
}

func resolveVideoActionFeedbackMetricsSpec(anchor: String, emphasized: Bool, backgroundAlphaOverride: Float? = nil) -> VideoActionFeedbackMetricsSpec {
    let alignment: String
    switch anchor {
    case "BottomCenter": alignment = "BottomCenter"
    case "BottomTrailing": alignment = "BottomEnd"
    default: alignment = "Center"
    }
    return VideoActionFeedbackMetricsSpec(
        alignment: alignment,
        horizontalPaddingDp: emphasized ? 24 : 20,
        verticalPaddingDp: emphasized ? 14 : 12,
        minWidthDp: emphasized ? 160 : 120,
        maxWidthDp: emphasized ? 320 : 280,
        backgroundAlpha: backgroundAlphaOverride ?? (emphasized ? 0.62 : 0.46),
        fontWeight: emphasized ? "SemiBold" : "Medium",
        enterInitialScale: 0.92,
        exitTargetScale: 0.96,
        textAlpha: 0.98,
        outerStartPaddingDp: 20,
        outerTopPaddingDp: 16
    )
}

func shouldShowVideoActionFeedbackSpec(visible: Bool, message: String?) -> Bool {
    let trimmed = (message ?? "").trimmingCharacters(in: .whitespacesAndNewlines)
    return visible && !trimmed.isEmpty
}

func resolveVideoActionFeedbackEndInsetDpSpec(sideInsetDp: Float) -> Float {
    max(sideInsetDp, 20)
}

func resolveVideoActionFeedbackFontSizeSpec(baseFontSize: Float, scale: Float) -> Float {
    baseFontSize * scale
}