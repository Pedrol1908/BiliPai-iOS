import Foundation

/// 上游 settings/diagnostics/StartupRecoveryActivity.kt 的 Swift 对照：启动诊断应急界面（仅用平台基础控件不加载主题/播放器栈；按系统夜间模式选主题；私有不转发外部 extra；复制日志与返回主界面）。
struct StartupRecoveryUiSpec: Equatable {
    var title: String = "启动诊断"
    var usesDarkTheme: Bool
    var usesPlatformWidgetsOnly: Bool = true
    var usesAppThemeOrBlurHelpers: Bool = false
    var forwardsExternalExtras: Bool = false
    var canCopyLogs: Bool = true
    var canOpenMainActivity: Bool = true
}

func resolveStartupRecoveryUiSpec(systemNightMode: Bool) -> StartupRecoveryUiSpec {
    StartupRecoveryUiSpec(usesDarkTheme: systemNightMode)
}

func shouldForwardStartupRecoveryIntentExtras() -> Bool { false }
func shouldLoadPlayerStackInStartupRecovery() -> Bool { false }