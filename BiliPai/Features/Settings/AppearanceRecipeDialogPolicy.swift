import Foundation

/// 上游 settings/AppearanceRecipeDialog.kt 的 Swift 对照：外观配方应用确认弹窗（配方预览主题、排除当前应用结果、内容滚动与对话框布局策略）。
struct AppearanceRecipeDialogSpec: Equatable {
    var recipeName: String
    var recipeId: String?
    var previewsTheme: Bool = true
    var contentScrolls: Bool = true
    var confirmLabel: String = "应用"
    var dismissLabel: String = "取消"
    var canApply: Bool
}

func resolveAppearanceRecipeDialogSpec(recipeName: String, recipeId: String?, alreadyApplied: Bool) -> AppearanceRecipeDialogSpec {
    let trimmed = recipeName.trimmingCharacters(in: .whitespacesAndNewlines)
    return AppearanceRecipeDialogSpec(recipeName: trimmed.isEmpty ? "外观配方" : trimmed, recipeId: recipeId, canApply: !alreadyApplied)
}

func shouldApplyAppearanceRecipeOnConfirm(canApply: Bool) -> Bool { canApply }
func shouldPreviewRecipeInsideDialogWithoutMutatingGlobalTheme() -> Bool { true }