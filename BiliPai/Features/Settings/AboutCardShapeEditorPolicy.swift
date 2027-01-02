import Foundation

/// 上游 settings/ui/AboutCardShapeEditor.kt 的 Swift 对照：关于卡片形状编辑（圆角与内边距范围钳制、实时预览、保存即重置默认与 IME 适配）。
struct AboutCardShapeEditorSpec: Equatable {
    var cornerRadiusDp: Float
    var verticalPaddingDp: Float
    var horizontalPaddingDp: Float
    var appliesImePadding: Bool = true
    var canReset: Bool
    var canSave: Bool
}

func resolveAboutCardShapeEditorSpec(cornerRadiusDp: Float, verticalPaddingDp: Float, horizontalPaddingDp: Float, defaultCornerRadiusDp: Float) -> AboutCardShapeEditorSpec {
    let corner = min(max(cornerRadiusDp, 0), 32)
    let vPad = min(max(verticalPaddingDp, 0), 32)
    let hPad = min(max(horizontalPaddingDp, 0), 48)
    return AboutCardShapeEditorSpec(cornerRadiusDp: corner, verticalPaddingDp: vPad, horizontalPaddingDp: hPad, canReset: abs(corner - defaultCornerRadiusDp) > 0.01 || vPad > 0 || hPad > 0, canSave: true)
}

func shouldDismissAboutCardShapeEditorOnBack() -> Bool { true }