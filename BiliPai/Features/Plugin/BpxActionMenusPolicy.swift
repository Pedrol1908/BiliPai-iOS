import Foundation

/// 上游 plugin/bpx/BpxActionMenus.kt 的 Swift 对照：BPX 操作菜单（复制脚本源码/链接、浏览器打开、查看运行日志、生命周期恢复时刷新与复制提示）。
enum BpxActionMenuAction: String, CaseIterable, Equatable {
    case copySource = "COPY_SOURCE", copyLink = "COPY_LINK", openInBrowser = "OPEN_IN_BROWSER", viewLogs = "VIEW_LOGS"
}

struct BpxActionMenusSpec: Equatable {
    var actions: [BpxActionMenuAction]
    var refreshOnLifecycleResume: Bool = true
    var showsCopyFeedback: Bool = true
    var sourceAvailable: Bool
    var linkAvailable: Bool
}

func resolveBpxActionMenusSpec(sourceAvailable: Bool, linkUrl: String?, hasLogs: Bool) -> BpxActionMenusSpec {
    var actions: [BpxActionMenuAction] = []
    if sourceAvailable { actions.append(.copySource) }
    if let url = linkUrl, !url.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty {
        actions.append(.copyLink)
        actions.append(.openInBrowser)
    }
    if hasLogs { actions.append(.viewLogs) }
    return BpxActionMenusSpec(actions: actions, sourceAvailable: sourceAvailable, linkAvailable: linkUrl?.isEmpty == false)
}

func shouldRefreshBpxMenuOnLifecycleResume(newStateIsResumed: Bool) -> Bool { newStateIsResumed }