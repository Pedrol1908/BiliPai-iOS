import Foundation

/// 上游 video/ui/section/SponsorVideoLinkDialog.kt 的 Swift 对照：视频链接提交到 SponsorBlock 弹窗（插件启用、数据源模式、载入/提交/成功/失败状态与可复制链接）。
struct SponsorVideoLinkDialogSpec: Equatable {
    var visible: Bool
    var loaded: Bool
    var isLoading: Bool
    var isSubmitting: Bool
    var errorMessage: String?
    var canSubmit: Bool
    var canCopyLink: Bool
    var dataSourceMode: String
}

func resolveSponsorVideoLinkDialogSpec(pluginEnabled: Bool, loaded: Bool, isLoading: Bool, isSubmitting: Bool, errorMessage: String?, dataSourceMode: String) -> SponsorVideoLinkDialogSpec {
    let trimmed = errorMessage?.trimmingCharacters(in: .whitespacesAndNewlines) ?? ""
    let visible = pluginEnabled && dataSourceMode != "LOCAL_ONLY"
    return SponsorVideoLinkDialogSpec(visible: visible, loaded: loaded, isLoading: isLoading, isSubmitting: isSubmitting, errorMessage: trimmed.isEmpty ? nil : trimmed, canSubmit: visible && loaded && !isLoading && !isSubmitting, canCopyLink: loaded, dataSourceMode: dataSourceMode)
}

func shouldDismissSponsorVideoLinkDialogOnSuccess(succeeded: Bool) -> Bool { succeeded }