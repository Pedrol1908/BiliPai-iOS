import Foundation

/// 上游 home/HomeComponents.kt 的 Swift 对照：首页通用弹窗与错误态（欢迎弹窗打开 GitHub、错误提示 + 重试、空态与分段选项映射）。
struct HomeErrorStateSpec: Equatable {
    var title: String
    var message: String
    var retryLabel: String = "重试"
    var showsRetry: Bool = true
}

func resolveHomeErrorStateSpec(message: String?, canRetry: Bool) -> HomeErrorStateSpec {
    let trimmed = message?.trimmingCharacters(in: .whitespacesAndNewlines) ?? ""
    return HomeErrorStateSpec(title: "加载失败", message: trimmed.isEmpty ? "请稍后重试" : trimmed, showsRetry: canRetry)
}

func resolveWelcomeDialogConfirmAction() -> String { "CONFIRM" }
func shouldOpenWelcomeDialogGithubLinkOnTap() -> Bool { true }