import Foundation

/// 上游 dynamic/components/RepostDialog.kt 的 Swift 对照：转发动态弹层（2000 字上限、0.85 屏高、16dp 内边距/8dp 间距、3-5 行输入、发布中禁止关闭/勾选/编辑、@ 追加后长度校验、话题提交需文中含 #名称#、失败恢复可重试）。
let REPOST_DEFAULT_CONTENT_KEY = "repost"
let REPOST_TEXT_MAX_LENGTH = 2000
let REPOST_SHEET_MAX_HEIGHT_FRACTION: Float = 0.85
let REPOST_SHEET_PADDING_DP: Float = 16
let REPOST_SHEET_ITEM_SPACING_DP: Float = 8
let REPOST_INPUT_MIN_LINES = 3
let REPOST_INPUT_MAX_LINES = 5

struct RepostDraftSpec: Equatable {
    var text: String = ""
    var alsoComment: Bool = false
    var posting: Bool = false
    var topicName: String? = nil
}

func clampRepostTextSpec(_ text: String) -> String {
    if text.utf16.count <= REPOST_TEXT_MAX_LENGTH { return text }
    var out = ""
    for ch in text {
        if (out + String(ch)).utf16.count > REPOST_TEXT_MAX_LENGTH { break }
        out.append(ch)
    }
    return out
}

func shouldDismissRepostSheetOnBackdropSpec(posting: Bool) -> Bool {
    !posting
}

func canStartRepostSpec(posting: Bool) -> Bool {
    !posting
}

func resolveRepostPostingStateAfterResultSpec(success: Bool) -> Bool {
    !success
}

func resolveRepostMentionAppendTextSpec(currentText: String, selectedNames: [String]) -> String? {
    let appended = selectedNames.map { "@\($0) " }.joined()
    let next = currentText + appended
    return next.utf16.count <= REPOST_TEXT_MAX_LENGTH ? next : nil
}

func resolveRepostTopicForSubmitSpec(topicId: Int64, topicName: String, text: String) -> (id: Int64, name: String)? {
    let marker = "#\(topicName)#"
    return text.contains(marker) ? (topicId, topicName) : nil
}