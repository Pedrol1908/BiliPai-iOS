import Foundation

/// 上游 settings/update/AppUpdateDialogHost.kt 的 Swift 对照：应用更新弹窗（发布页/测试页 URL、5 状态主按钮文案、5 状态状态文本与进度百分比/GitHub 回退提示、进行中=DOWNLOADING|QUEUED、主/次按钮显示门控、镜像校验失败与未知来源提示、SHA-256 合法性）。
let GITHUB_RELEASE_DOWNLOAD_URL = "https://github.com/jay3-yy/BiliPai/releases/latest"
let GITHUB_TEST_DOWNLOAD_URL = "https://github.com/jay3-yy/BiliPai/releases"
let APP_UPDATE_UNKNOWN_SOURCES_TOAST = "请先允许安装未知来源应用"
let APP_UPDATE_MIRROR_UNVERIFIABLE_TOAST = "此版本无法校验镜像下载，请使用 GitHub 下载"

func isActiveAppUpdateDownloadSpec(status: String) -> Bool {
    status == "DOWNLOADING" || status == "QUEUED"
}

func appUpdatePrimaryLabelSpec(status: String, hasAsset: Bool) -> String {
    if status == "COMPLETED" { return "安装更新" }
    if status == "QUEUED" { return "等待下载" }
    if status == "DOWNLOADING" { return "下载中" }
    if !hasAsset { return "前往下载" }
    return "下载更新"
}

func appUpdateStatusTextSpec(status: String, usedGitHubFallback: Bool, progress: Float, errorMessage: String?) -> String {
    switch status {
    case "QUEUED": return "等待网络后开始下载"
    case "DOWNLOADING":
        let label = usedGitHubFallback ? "已切换到 GitHub 下载" : "正在下载"
        return "\(label) · \(Int(progress * 100))%"
    case "COMPLETED": return usedGitHubFallback ? "已从 GitHub 下载，可以安装" : "下载完成，可以安装"
    case "FAILED":
        let trimmed = (errorMessage ?? "").trimmingCharacters(in: .whitespacesAndNewlines)
        return trimmed.isEmpty ? "下载失败，请稍后重试" : errorMessage!
    default: return ""
    }
}

func shouldShowAppUpdatePrimaryActionSpec(showReleaseNotesOnly: Bool, hasAsset: Bool) -> Bool {
    !showReleaseNotesOnly || hasAsset
}

func shouldShowAppUpdateSecondaryActionSpec(showReleaseNotesOnly: Bool, status: String) -> Bool {
    !showReleaseNotesOnly || isActiveAppUpdateDownloadSpec(status: status)
}

func isAppUpdateSha256Spec(_ value: String?) -> Bool {
    guard let value = value else { return false }
    return value.range(of: "^[0-9a-fA-F]{64}$", options: .regularExpression) != nil
}

func shouldOpenCustomMirrorDialogSpec(mirrorSourceIsCustom: Bool, customPrefixEmpty: Bool) -> Bool {
    mirrorSourceIsCustom && customPrefixEmpty
}