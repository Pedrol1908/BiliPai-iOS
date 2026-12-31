import Foundation

/// 上游 AppUpdateInstallPolicy.kt 的 Swift 对照：Android 8+ 未知来源安装权限跳转判定。
enum AppUpdateInstallAction: Equatable {
    case startInstall
    case openUnknownSourcesSettings
}

enum AppUpdateInstallPolicy {
    static func resolveAppUpdateInstallAction(sdkInt: Int, canRequestPackageInstalls: Bool) -> AppUpdateInstallAction {
        if sdkInt >= 26 && !canRequestPackageInstalls { return .openUnknownSourcesSettings }
        return .startInstall
    }
}