import Foundation

/// 上游 video/ui/components/CommentInputDialog.kt 的 Swift 对照：评论输入弹层（7 个尺寸常量、24 表情颜文字、表情页签优先级、平板/横屏四套布局尺寸、自动弹键盘与可发送条件、进度插入文本与 @ 提及 saver 三元组）。
let COMMENT_INPUT_EXPAND_BUTTON_SIZE_DP = 40
let COMMENT_INPUT_EXPAND_ICON_SIZE_DP = 16
let COMMENT_INPUT_EXPAND_ICON_INSET_DP = 7
let COMMENT_INPUT_EDITOR_HORIZONTAL_PADDING_DP = 8
let COMMENT_INPUT_EDITOR_TOP_PADDING_DP = 20
let COMMENT_INPUT_EDITOR_BOTTOM_PADDING_DP = 8
let COMMENT_INPUT_TOOLBAR_TOP_GAP_DP = 8

let COMMENT_INPUT_KAOMOJIS: [String] = [
    "(⌒▽⌒)", "（￣▽￣）", "(=・ω・=)", "(｀・ω・´)",
    "(〜￣△￣)〜", "(･∀･)", "(°∀°)ﾉ", "(￣3￣)",
    "╮(￣▽￣)╭", "( ´_ゝ｀)", "_(:3」∠)_", "(;¬_¬)",
    "(ﾟДﾟ≡ﾟДﾟ)", "(ノ=Д=)ノ┻━┻", "Σ( ￣□￣||)", "(´；ω；`)",
    "（/TДT)/", "(^・ω・^ )", "(●￣(ｴ)￣●)", "ε=ε=(ノ≧∇≦)ノ",
    "( >﹏<。)", "( *・ω・)✄╰ひ╯", "(╬￣皿￣)凸", "⊙__⊙"
]

struct CommentInputDialogLayoutPolicySpec: Equatable {
    let inputBoxMinHeightDp: Int
    let inputBoxMaxHeightDp: Int
    let emojiPanelHeightDp: Int
    let sheetHorizontalPaddingDp: Int
    let sheetTopPaddingDp: Int
    let toolbarToolButtonSizeDp: Int
    let toolbarToolSpacingDp: Int
    let sendButtonHorizontalPaddingDp: Int
}

struct CommentMentionSpec: Equatable {
    let start: Int
    let name: String
    let uid: Int64
}

func commentEmoteTabPrioritySpec(id: Int64) -> Int {
    switch id {
    case 1: return 0
    case 2: return 1
    case 53: return 2
    case 4, -1: return 3
    case -2: return 5
    default: return 4
    }
}

func resolveCommentInputDialogLayoutPolicySpec(isLandscape: Bool, isTablet: Bool = false) -> CommentInputDialogLayoutPolicySpec {
    if isTablet && isLandscape {
        return CommentInputDialogLayoutPolicySpec(inputBoxMinHeightDp: 96, inputBoxMaxHeightDp: 168, emojiPanelHeightDp: 240, sheetHorizontalPaddingDp: 16, sheetTopPaddingDp: 12, toolbarToolButtonSizeDp: 44, toolbarToolSpacingDp: 4, sendButtonHorizontalPaddingDp: 20)
    }
    if isTablet {
        return CommentInputDialogLayoutPolicySpec(inputBoxMinHeightDp: 120, inputBoxMaxHeightDp: 200, emojiPanelHeightDp: 320, sheetHorizontalPaddingDp: 16, sheetTopPaddingDp: 12, toolbarToolButtonSizeDp: 44, toolbarToolSpacingDp: 4, sendButtonHorizontalPaddingDp: 18)
    }
    if isLandscape {
        return CommentInputDialogLayoutPolicySpec(inputBoxMinHeightDp: 64, inputBoxMaxHeightDp: 112, emojiPanelHeightDp: 196, sheetHorizontalPaddingDp: 12, sheetTopPaddingDp: 10, toolbarToolButtonSizeDp: 40, toolbarToolSpacingDp: 2, sendButtonHorizontalPaddingDp: 18)
    }
    return CommentInputDialogLayoutPolicySpec(inputBoxMinHeightDp: 84, inputBoxMaxHeightDp: 136, emojiPanelHeightDp: 280, sheetHorizontalPaddingDp: 12, sheetTopPaddingDp: 10, toolbarToolButtonSizeDp: 40, toolbarToolSpacingDp: 2, sendButtonHorizontalPaddingDp: 16)
}

func shouldAutoShowCommentKeyboardSpec(visible: Bool, canInputComment: Bool, showEmojiPanel: Bool) -> Bool {
    visible && canInputComment && !showEmojiPanel
}

func resolveCommentProgressInsertTextSpec(positionMs: Int64, formattedDuration: String) -> String {
    " \(formattedDuration) "
}

func canPublishCommentDraftSpec(text: String, selectedImageCount: Int, canInputComment: Bool, isSending: Bool) -> Bool {
    if !canInputComment || isSending { return false }
    let blank = text.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty
    return !blank || selectedImageCount > 0
}

func encodeCommentMentionSaverSpec(_ mentions: [CommentMentionSpec]) -> [Any] {
    var out: [Any] = []
    for mention in mentions {
        out.append(mention.start)
        out.append(mention.name)
        out.append(mention.uid)
    }
    return out
}

func decodeCommentMentionSaverSpec(_ values: [Any]) -> [CommentMentionSpec] {
    var out: [CommentMentionSpec] = []
    var i = 0
    while i + 2 < values.count {
        if let start = values[i] as? Int, let name = values[i + 1] as? String, let uid = values[i + 2] as? Int64 {
            out.append(CommentMentionSpec(start: start, name: name, uid: uid))
        }
        i += 3
    }
    return out
}