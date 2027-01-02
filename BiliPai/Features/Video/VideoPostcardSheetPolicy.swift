import Foundation

/// 上游 video/postcard/VideoPostcardSheet.kt 的 Swift 对照：台词明信片入口提示胶囊与编辑弹层（提示胶囊 4500ms 自动消失、减动效只淡变否则纵向滑入/滑出半个高度；胶囊底色 surfaceContainerHigh 0.96、tonal 与 shadow 均 6dp、内边距 8/6/6/6 间距 8、预览 52×34 圆角、按钮依次 明信片 w10b_postcard_pill_label / OCR w10b_ocr_pill_label（可空）/ 批注 w10b_annot_pill_label（可空）/ 分享原图 w10b_share_screenshot_cd（34dp 按钮内 17dp 图标）/ 关闭 w10b_dismiss_hint_cd（30dp 按钮内 15dp 图标），触发均带 TextHandleMove 触感；编辑弹层：模板默认 CINEMA、台词初值取 draft.initialQuote、心情与显示元数据（默认 true）可改，变化后延迟 160ms 重渲染预览并置 rendering；保存需有预览且非忙碌，成功长按触感 + w10b_postcard_saved_toast，失败 w10b_save_failed_retry，保存前置存储权限门控；弹层最大高 0.88 屏高、内边距 16/8 间距 12，忙碌时禁止关闭与返回）。
let POSTCARD_HINT_AUTO_DISMISS_MS = 4500
let POSTCARD_HINT_BG_ALPHA: Float = 0.96
let POSTCARD_HINT_ELEVATION_DP: Float = 6
let POSTCARD_HINT_PADDING_START_DP: Float = 8
let POSTCARD_HINT_PADDING_END_DP: Float = 6
let POSTCARD_HINT_PADDING_V_DP: Float = 6
let POSTCARD_HINT_SPACING_DP: Float = 8
let POSTCARD_HINT_PREVIEW_WIDTH_DP: Float = 52
let POSTCARD_HINT_PREVIEW_HEIGHT_DP: Float = 34
let POSTCARD_HINT_ACTION_ICON_DP: Float = 16
let POSTCARD_HINT_SHARE_BUTTON_DP: Float = 34
let POSTCARD_HINT_SHARE_ICON_DP: Float = 17
let POSTCARD_HINT_DISMISS_BUTTON_DP: Float = 30
let POSTCARD_HINT_DISMISS_ICON_DP: Float = 15
let POSTCARD_SHEET_MAX_HEIGHT_FRACTION: Float = 0.88
let POSTCARD_SHEET_PADDING_H_DP: Float = 16
let POSTCARD_SHEET_PADDING_V_DP: Float = 8
let POSTCARD_SHEET_SECTION_SPACING_DP: Float = 12
let POSTCARD_RENDER_DEBOUNCE_MS = 160
let POSTCARD_DEFAULT_TEMPLATE = "CINEMA"
let POSTCARD_PILL_LABEL_RESOURCE = "w10b_postcard_pill_label"
let POSTCARD_OCR_PILL_LABEL_RESOURCE = "w10b_ocr_pill_label"
let POSTCARD_ANNOT_PILL_LABEL_RESOURCE = "w10b_annot_pill_label"
let POSTCARD_SHARE_SCREENSHOT_CD_RESOURCE = "w10b_share_screenshot_cd"
let POSTCARD_DISMISS_HINT_CD_RESOURCE = "w10b_dismiss_hint_cd"
let POSTCARD_SAVED_PREVIEW_CD_RESOURCE = "w10b_postcard_saved_preview_cd"
let POSTCARD_SAVED_TOAST_RESOURCE = "w10b_postcard_saved_toast"
let POSTCARD_SAVE_FAILED_TOAST_RESOURCE = "w10b_save_failed_retry"

func resolvePostcardHintAutoDismissDelayMsSpec(hasDraft: Bool) -> Int? {
    hasDraft ? POSTCARD_HINT_AUTO_DISMISS_MS : nil
}

func resolvePostcardHintTransitionKindSpec(reduceMotion: Bool) -> (enterSlide: Bool, exitSlide: Bool) {
    (reduceMotion ? false : true, reduceMotion ? false : true)
}

func resolvePostcardHintSlideFractionSpec() -> Float {
    0.5
}

func shouldShowPostcardOcrActionSpec(hasExtractText: Bool) -> Bool {
    hasExtractText
}

func shouldShowPostcardAnnotateActionSpec(hasAnnotateFrame: Bool) -> Bool {
    hasAnnotateFrame
}

func resolvePostcardSheetDefaultTemplateSpec() -> String {
    POSTCARD_DEFAULT_TEMPLATE
}

func resolvePostcardSheetDefaultShowMetadataSpec() -> Bool {
    true
}

func resolvePostcardSheetDefaultMoodNoteSpec() -> String {
    ""
}

func resolvePostcardSheetMaxHeightDpSpec(screenHeightDp: Float) -> Float {
    screenHeightDp * POSTCARD_SHEET_MAX_HEIGHT_FRACTION
}

func shouldStartPostcardRenderSpec(draftImageUriChanged: Bool, templateChanged: Bool, quoteChanged: Bool, moodChanged: Bool, showMetadataChanged: Bool) -> Bool {
    draftImageUriChanged || templateChanged || quoteChanged || moodChanged || showMetadataChanged
}

func canSavePostcardToGallerySpec(hasPreviewBitmap: Bool, busy: Bool) -> Bool {
    hasPreviewBitmap && !busy
}

func resolvePostcardSaveToastResourceSpec(savedUriNonNil: Bool) -> String {
    savedUriNonNil ? POSTCARD_SAVED_TOAST_RESOURCE : POSTCARD_SAVE_FAILED_TOAST_RESOURCE
}

func shouldAllowPostcardSheetDismissSpec(busy: Bool) -> Bool {
    !busy
}

func shouldAllowPostcardBackPressSpec(busy: Bool) -> Bool {
    !busy
}

func resolvePostcardShareUriGateSpec(rendering: Bool) -> Bool {
    !rendering
}

func shouldForwardPostcardDraftSpec(hasAction: Bool) -> Bool {
    hasAction
}

func resolvePostcardHintIconResourceSpec(kind: String) -> String {
    switch kind {
    case "open": return POSTCARD_PILL_LABEL_RESOURCE
    case "ocr": return POSTCARD_OCR_PILL_LABEL_RESOURCE
    case "annotate": return POSTCARD_ANNOT_PILL_LABEL_RESOURCE
    default: return POSTCARD_PILL_LABEL_RESOURCE
    }
}

func shouldHidePostcardPillSpec(draftPresent: Bool) -> Bool {
    !draftPresent
}

func resolvePostcardSavePermissionRequirementSpec() -> Bool {
    true
}