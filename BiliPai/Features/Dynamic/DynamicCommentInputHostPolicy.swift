import Foundation

/// 上游 dynamic/components/DynamicCommentInputHost.kt 的 Swift 对照：动态评论共享输入弹层宿主（草稿键 = 前缀 + 会话；发送中禁用；与底部 Sheet 为兄弟节点避免嵌套）。
struct DynamicCommentComposerSpec: Equatable {
    var visible: Bool
    var draftKey: String
    var isSending: Bool
    var canSubmit: Bool
    var commentRootInputHint: String
    var isSiblingOfBottomSheet: Bool = true
}

func resolveDynamicCommentDraftKey(prefix: String, sessionKey: String) -> String { "\(prefix)|\(sessionKey)" }

func resolveDynamicCommentComposerSpec(visible: Bool, draftKeyPrefix: String, sessionKey: String, isSending: Bool, draftText: String) -> DynamicCommentComposerSpec {
    let trimmed = draftText.trimmingCharacters(in: .whitespacesAndNewlines)
    return DynamicCommentComposerSpec(visible: visible, draftKey: resolveDynamicCommentDraftKey(prefix: draftKeyPrefix, sessionKey: sessionKey), isSending: isSending, canSubmit: !isSending && !trimmed.isEmpty, commentRootInputHint: "发条友善的评论")
}

func shouldMountDynamicCommentInputAsSiblingOfSheet() -> Bool { true }