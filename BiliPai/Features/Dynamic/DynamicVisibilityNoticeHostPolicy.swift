import Foundation

/// 上游 dynamic/visibility/DynamicVisibilityNoticeHost.kt 的 Swift 对照：发布结果提示仅展示当前账号、前台 RESUMED 时第一条未处理通知；手动检查允许点外关闭。
func resolveVisibleDynamicVisibilityNotice(notices: [DynamicVisibilityNotice], currentAccountIdentity: String, lifecycleState: String) -> DynamicVisibilityNotice? {
    if lifecycleState.lowercased() != "resumed" { return nil }
    return notices.first { $0.accountIdentity == currentAccountIdentity }
}

func shouldDismissDynamicVisibilityNoticeOnOutsideClick(_ notice: DynamicVisibilityNotice) -> Bool {
    notice.manual
}

func shouldShowDynamicVisibilityNoticeContentText(_ notice: DynamicVisibilityNotice) -> Bool {
    guard let text = notice.text else { return false }
    return !text.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty
}

func dynamicVisibilityNoticeContentLine(_ notice: DynamicVisibilityNotice) -> String? {
    guard shouldShowDynamicVisibilityNoticeContentText(notice), let text = notice.text else { return nil }
    return "内容：\(text)"
}