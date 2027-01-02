import Foundation

/// 上游 list/PersonalRecapShareSheet.kt 的 Swift 对照：年度回顾分享面板（预览图、保存图片、系统分享、复制链接、触感反馈与导航栏内边距）。
struct PersonalRecapShareSheetSpec: Equatable {
    var visible: Bool
    var canSaveImage: Bool
    var canShareImage: Bool
    var canCopyLink: Bool
    var triggersHaptic: Bool
    var appliesNavigationBarPadding: Bool = true
}

func resolvePersonalRecapShareSheetSpec(visible: Bool, hasBitmap: Bool, hasShareUrl: Bool) -> PersonalRecapShareSheetSpec {
    PersonalRecapShareSheetSpec(visible: visible, canSaveImage: visible && hasBitmap, canShareImage: visible && hasBitmap, canCopyLink: visible && hasShareUrl, triggersHaptic: visible && (hasBitmap || hasShareUrl))
}

func shouldDismissPersonalRecapShareSheetAfterSave(saveSucceeded: Bool) -> Bool { saveSucceeded }