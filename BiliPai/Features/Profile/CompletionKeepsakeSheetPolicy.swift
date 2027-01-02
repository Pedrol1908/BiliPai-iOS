import Foundation

/// 上游 personal/CompletionKeepsakeSheet.kt 的 Swift 对照：完结留念弹层（16/10 边距与 12 间距、徽章行 8 间距与 10/5 内边距、96x60 封面 16:10、标题区 4 间距、反思 140 字与 3 行、底部 8/按钮 10 间距与权重 1/1.4、保存前 trim 与长按触感、编辑/新结局文案资源键）。
let COMPLETION_KEEPSAKE_HORIZONTAL_PADDING_DP: Float = 16
let COMPLETION_KEEPSAKE_VERTICAL_PADDING_DP: Float = 10
let COMPLETION_KEEPSAKE_SECTION_SPACING_DP: Float = 12
let COMPLETION_KEEPSAKE_BADGE_ROW_SPACING_DP: Float = 8
let COMPLETION_KEEPSAKE_BADGE_PADDING_H_DP: Float = 10
let COMPLETION_KEEPSAKE_BADGE_PADDING_V_DP: Float = 5
let COMPLETION_KEEPSAKE_BADGE_ICON_DP: Float = 15
let COMPLETION_KEEPSAKE_COVER_WIDTH_DP: Float = 96
let COMPLETION_KEEPSAKE_COVER_HEIGHT_DP: Float = 60
let COMPLETION_KEEPSAKE_COVER_ASPECT_RATIO: Float = 1.6
let COMPLETION_KEEPSAKE_TITLE_SPACING_DP: Float = 4
let COMPLETION_KEEPSAKE_REFLECTION_MAX_CHARS = 140
let COMPLETION_KEEPSAKE_REFLECTION_MAX_LINES = 3
let COMPLETION_KEEPSAKE_BUTTON_ROW_BOTTOM_PADDING_DP: Float = 8
let COMPLETION_KEEPSAKE_BUTTON_SPACING_DP: Float = 10
let COMPLETION_KEEPSAKE_SAVE_BUTTON_WEIGHT: Float = 1.4

func clampCompletionKeepsakeReflectionSpec(_ reflection: String) -> String {
    if reflection.count <= COMPLETION_KEEPSAKE_REFLECTION_MAX_CHARS { return reflection }
    return String(reflection.prefix(COMPLETION_KEEPSAKE_REFLECTION_MAX_CHARS))
}

func resolveCompletionKeepsakeSavedReflectionSpec(_ reflection: String) -> String {
    reflection.trimmingCharacters(in: .whitespacesAndNewlines)
}

func resolveCompletionKeepsakeHeaderTitleResourceSpec(isEditing: Bool) -> String {
    isEditing ? "w14_ks_edit_note" : "w14_ks_congrats_title"
}

func resolveCompletionKeepsakeDismissLabelResourceSpec(isEditing: Bool) -> String {
    isEditing ? "w14_cancel" : "w14_ks_skip_now"
}

func resolveCompletionKeepsakeConfirmLabelResourceSpec(isEditing: Bool) -> String {
    isEditing ? "w14_ks_save_edit" : "w14_ks_collect"
}

func resolveCompletionKeepsakeMetaResourceSpec() -> String { "w14_ks_meta_fmt" }

func shouldShowCompletionKeepsakeCoverSpec(coverUrl: String) -> Bool {
    !coverUrl.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty
}