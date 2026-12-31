import Foundation

/// 上游 AppUpdateUiPolicy.kt 的 Swift 对照：更新弹窗模式、自动检查副标题与入口检查条件。
enum AppUpdateDialogMode: Equatable {
    case none, updateAvailable, changelog
}

enum AppUpdateUiPolicy {
    static func resolveDialogMode(isUpdateAvailable: Bool, shouldOpenReleaseNotes: Bool) -> AppUpdateDialogMode {
        if isUpdateAvailable { return .updateAvailable }
        if shouldOpenReleaseNotes { return .changelog }
        return .none
    }

    static func resolveAutoCheckSubtitle(autoCheckEnabled: Bool) -> String {
        autoCheckEnabled ? "进入应用时自动检查新版本" : "关闭后仅手动检查"
    }

    static func shouldRunAppEntryAutoCheck(autoCheckEnabled: Bool, gateAllowsCheck: Bool) -> Bool {
        autoCheckEnabled && gateAllowsCheck
    }
}
