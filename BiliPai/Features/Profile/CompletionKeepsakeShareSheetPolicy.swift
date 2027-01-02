import Foundation

/// 上游 personal/CompletionKeepsakeShareSheet.kt 的 Swift 对照：完赛纪念品分享面板（预览图、保存与分享、复制链接、触感与导航栏内边距）。
struct CompletionKeepsakeShareSheetSpec: Equatable {
    var visible: Bool
    var keepsakeId: String
    var canSaveImage: Bool
    var canShareImage: Bool
    var canCopyText: Bool
    var triggersHaptic: Bool
    var appliesNavigationBarPadding: Bool = true
}

func resolveCompletionKeepsakeShareSheetSpec(visible: Bool, keepsakeId: String, hasImage: Bool, hasShareText: Bool) -> CompletionKeepsakeShareSheetSpec {
    CompletionKeepsakeShareSheetSpec(visible: visible, keepsakeId: keepsakeId, canSaveImage: visible && hasImage, canShareImage: visible && hasImage, canCopyText: visible && hasShareText, triggersHaptic: visible)
}

func shouldMarkCompletionKeepsakeSharedAfterShare(succeeded: Bool) -> Bool { succeeded }