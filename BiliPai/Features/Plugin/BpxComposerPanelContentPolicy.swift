import Foundation

/// 上游 plugin/bpx/BpxComposerPanelContent.kt 的 Swift 对照：BPX 输入面板内容（预览横幅 > 选项横幅 > 贴纸错误 > 键盘的优先级，选项在加载贴纸或禁用时不可选）。
struct BpxComposerPendingPreviewSpec: Equatable { var sourceLabel: String; var replacementText: String; var toast: String? }
struct BpxComposerPendingChoicesSpec: Equatable { var sourceLabel: String; var choiceCount: Int; var toast: String? }

enum BpxComposerBannerKindSpec: String, Equatable { case preview = "PREVIEW", choices = "CHOICES", stickerError = "STICKER_ERROR", none = "NONE" }

func resolveBpxComposerBannerKindSpec(pendingPreview: BpxComposerPendingPreviewSpec?, pendingChoices: BpxComposerPendingChoicesSpec?, stickerError: String?) -> BpxComposerBannerKindSpec {
    if pendingPreview != nil { return .preview }
    if let choices = pendingChoices, choices.choiceCount > 0 { return .choices }
    if let error = stickerError?.trimmingCharacters(in: .whitespacesAndNewlines), !error.isEmpty { return .stickerError }
    return .none
}

func isBpxComposerChoicesEnabled(enabled: Bool, loadingStickerUrl: String?) -> Bool {
    enabled && (loadingStickerUrl?.trimmingCharacters(in: .whitespacesAndNewlines) ?? "").isEmpty
}

func isBpxComposerApplyPreviewEnabled(runningScriptLabel: String?) -> Bool {
    (runningScriptLabel?.trimmingCharacters(in: .whitespacesAndNewlines) ?? "").isEmpty
}