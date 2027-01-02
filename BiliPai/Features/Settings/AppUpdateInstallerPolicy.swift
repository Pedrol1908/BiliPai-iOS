import Foundation

/// 上游 settings/update/AppUpdateInstaller.kt 的 Swift 对照：APK 安装动作（Android O+ 需未知来源权限；缺失 APK 抛出提示；URI 读权限授权）。
enum AppUpdateInstallerInstallAction: String, Equatable {
    case openUnknownSourcesSettings = "OPEN_UNKNOWN_SOURCES_SETTINGS"
    case launchPackageInstaller = "LAUNCH_PACKAGE_INSTALLER"
}

func resolveAppUpdateInstallAction(sdkInt: Int, canRequestPackageInstalls: Bool) -> AppUpdateInstallerInstallAction {
    if sdkInt >= 26 && !canRequestPackageInstalls { return .openUnknownSourcesSettings }
    return .launchPackageInstaller
}

func resolveAppUpdateInstallMimeType() -> String { "application/vnd.android.package-archive" }
func shouldGrantAppUpdateInstallerReadPermission() -> Bool { true }
func shouldMarkAppUpdateInstallStartedAfterLaunch() -> Bool { true }

func validateAppUpdateApkFile(apkPath: String) -> String? {
    let trimmed = apkPath.trimmingCharacters(in: .whitespacesAndNewlines)
    return trimmed.isEmpty ? "APK 文件不存在: \(apkPath)" : nil
}