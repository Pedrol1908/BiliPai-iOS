import Foundation

/// 上游 video/ocr/VideoFrameOcrSheet.kt 的 Swift 对照：视频帧 OCR 弹层（识别列表高度 clamp(屏高*0.45,140,380)dp；图片 URI 变化重置 loading/error 并整轮识别，成功全选所有块、失败清空块与选择并显示消息；选中拼接文本决定复制/插入笔记按钮可用性；时间戳按 positionMs/1000 不早于 0 格式化；标题与副标题资源键、全选/取消全选切换、加载 32dp 纵向留白与 10dp 间距、块行内边距 10/8 且选中底色 secondaryContainer alpha 0.55、按钮间距 10dp、复制写剪贴板 BiliPai OCR 并 toast 后关闭、插入笔记先关闭再回传 (selectedText, "", positionMs)）。
let VIDEO_OCR_LIST_HEIGHT_FRACTION: Float = 0.45
let VIDEO_OCR_LIST_MIN_HEIGHT_DP: Float = 140
let VIDEO_OCR_LIST_MAX_HEIGHT_DP: Float = 380
let VIDEO_OCR_SHEET_PADDING_H_DP: Float = 20
let VIDEO_OCR_SHEET_PADDING_V_DP: Float = 12
let VIDEO_OCR_SECTION_SPACING_DP: Float = 12
let VIDEO_OCR_LOADING_VERTICAL_PADDING_DP: Float = 32
let VIDEO_OCR_LOADING_SPACING_DP: Float = 10
let VIDEO_OCR_MESSAGE_VERTICAL_PADDING_DP: Float = 16
let VIDEO_OCR_BLOCK_SPACING_DP: Float = 8
let VIDEO_OCR_ROW_PADDING_H_DP: Float = 10
let VIDEO_OCR_ROW_PADDING_V_DP: Float = 8
let VIDEO_OCR_ROW_INNER_SPACING_DP: Float = 8
let VIDEO_OCR_ROW_TEXT_TOP_PADDING_DP: Float = 6
let VIDEO_OCR_BLOCK_SELECTED_BG_ALPHA: Float = 0.55
let VIDEO_OCR_ACTION_SPACING_DP: Float = 10
let VIDEO_OCR_CLIP_LABEL = "BiliPai OCR"
let VIDEO_OCR_TITLE_RESOURCE = "w10b_ocr_title"
let VIDEO_OCR_SUBTITLE_RESOURCE = "w10b_ocr_subtitle_fmt"
let VIDEO_OCR_SCANNING_RESOURCE = "w10b_ocr_scanning"
let VIDEO_OCR_EMPTY_RESOURCE = "w10b_ocr_empty"
let VIDEO_OCR_COPIED_RESOURCE = "w10b_ocr_copied"
let VIDEO_OCR_COPY_SELECTED_RESOURCE = "w10b_copy_selected"
let VIDEO_OCR_SELECT_ALL_RESOURCE = "w10b_select_all"
let VIDEO_OCR_DESELECT_ALL_RESOURCE = "w10b_deselect_all"
let VIDEO_OCR_ADD_TO_NOTE_RESOURCE = "w10b_add_to_private_note"

func resolveVideoOcrListMaxHeightDpSpec(screenHeightDp: Float) -> Float {
    min(max(screenHeightDp * VIDEO_OCR_LIST_HEIGHT_FRACTION, VIDEO_OCR_LIST_MIN_HEIGHT_DP), VIDEO_OCR_LIST_MAX_HEIGHT_DP)
}

func resolveVideoOcrTimestampLabelMsSpec(positionMs: Int64) -> Int64 {
    max(positionMs / 1000, 0)
}

func resolveVideoOcrSelectAllToggleSpec(blocksCount: Int, selectedCount: Int) -> String {
    selectedCount == blocksCount ? "deselectAll" : "selectAll"
}

func resolveVideoOcrSelectAllResourceSpec(allSelected: Bool) -> String {
    allSelected ? VIDEO_OCR_DESELECT_ALL_RESOURCE : VIDEO_OCR_SELECT_ALL_RESOURCE
}

func resolveVideoOcrBodyKindSpec(isLoading: Bool, hasError: Bool, blockCount: Int) -> String {
    if isLoading { return "loading" }
    if hasError { return "error" }
    if blockCount == 0 { return "empty" }
    return "blocks"
}

func resolveVideoOcrSelectionOnSuccessSpec(blockIds: [Int]) -> (blocks: [Int], selected: [Int]) {
    (blockIds, blockIds)
}

func resolveVideoOcrSelectionOnFailureSpec() -> (blocks: [Int], selected: [Int]) {
    ([], [])
}

func resolveVideoOcrSelectionToggleSpec(selected: [Int], blockId: Int, next: Bool) -> [Int] {
    if next {
        return selected.contains(blockId) ? selected : selected + [blockId]
    }
    return selected.filter { $0 != blockId }
}

func canUseVideoOcrSelectionActionSpec(selectedText: String) -> Bool {
    !selectedText.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty
}

func shouldShowVideoOcrInsertActionSpec(hasInsertHandler: Bool) -> Bool {
    hasInsertHandler
}

func resolveVideoOcrInsertPayloadSpec(selectedText: String, positionMs: Int64) -> (quote: String, moodNote: String, positionMs: Int64) {
    (selectedText, "", positionMs)
}