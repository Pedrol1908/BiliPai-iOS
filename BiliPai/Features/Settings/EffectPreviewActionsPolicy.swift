import Foundation

/// 上游 settings/EffectPreviewActions.kt 的 Swift 对照：玻璃/渐进模糊效果预览选择、对话框宽度与最大高度比例。
enum EffectPreviewSample: String, Equatable {
    case glass = "Glass", blur = "Blur"
}

struct EffectPreviewDialogLayout: Equatable {
    var maxWidthDp: Int = 480
    var minWidthDp: Int = 0
    var horizontalPaddingDp: Int = 16
    var maxHeightFraction: Float = 0.64
    var minHeightDp: Int = 80
}

func resolveEffectPreviewDialogLayout() -> EffectPreviewDialogLayout { EffectPreviewDialogLayout() }

func resolveEffectPreviewDialogMaxHeightDp(screenHeightDp: Float) -> Float {
    max(screenHeightDp, 0) * EffectPreviewDialogLayout().maxHeightFraction
}

func resolveEffectPreviewSample(selected: EffectPreviewSample?, uiStyle: String) -> EffectPreviewSample? {
    _ = uiStyle
    return selected
}

func shouldShowEffectPreviewActions(_ settings: [String: String]) -> Bool {
    !settings.isEmpty
}