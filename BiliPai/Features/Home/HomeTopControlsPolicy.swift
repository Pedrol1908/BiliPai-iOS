import Foundation

/// 上游 home/components/HomeTopControls.kt 的 Swift 对照：首页顶栏控件（头像/搜索/扫一扫入口、未登录回退人形图标、48dp 最小触控与按压位移）。
struct HomeTopControlsSpec: Equatable {
    var avatarUrl: String?
    var usesPersonPlaceholder: Bool
    var showsSearchEntry: Bool
    var showsScanEntry: Bool
    var minTouchSizeDp: Float = 48
    var usesPressShiftFeedback: Bool = true
}

func resolveHomeTopControlsSpec(avatarUrl: String?, loggedIn: Bool, showScan: Bool = true) -> HomeTopControlsSpec {
    let url = avatarUrl?.trimmingCharacters(in: .whitespacesAndNewlines) ?? ""
    let hasAvatar = loggedIn && !url.isEmpty
    return HomeTopControlsSpec(avatarUrl: hasAvatar ? url : nil, usesPersonPlaceholder: !hasAvatar, showsSearchEntry: true, showsScanEntry: showScan)
}

func shouldUseCircularHomeTopAvatar() -> Bool { true }