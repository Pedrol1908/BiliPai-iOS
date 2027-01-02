import Foundation

/// 上游 video/ui/components/DanmakuActionToolbar.kt 的 Swift 对照：弹幕操作工具条（复制/举报/查看用户/屏蔽用户入口、按权限显隐、横向滚动、弹窗贴近锚点）。
enum DanmakuToolbarAction: String, CaseIterable, Equatable {
    case copy = "COPY", report = "REPORT", profile = "PROFILE", blockUser = "BLOCK_USER"
}

struct DanmakuActionToolbarSpec: Equatable {
    var actions: [DanmakuToolbarAction]
    var horizontalScroll: Bool = true
    var contentDescription: String
    var popupOffsetYPx: Float
    var maxWidthPx: Float
}

func resolveDanmakuActionToolbarSpec(content: String, userHash: String, canReport: Bool, canBlockUser: Bool, anchorBottomPx: Float) -> DanmakuActionToolbarSpec {
    var actions: [DanmakuToolbarAction] = []
    if !content.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty { actions.append(.copy) }
    if canReport { actions.append(.report) }
    if !userHash.isEmpty { actions.append(.profile) }
    if canBlockUser && !userHash.isEmpty { actions.append(.blockUser) }
    return DanmakuActionToolbarSpec(actions: actions, contentDescription: "弹幕操作", popupOffsetYPx: max(anchorBottomPx, 0), maxWidthPx: 320)
}

func shouldEnableDanmakuToolbarCopy(content: String) -> Bool { !content.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty }