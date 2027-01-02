import Foundation

/// 上游 live/components/LiveDanmakuActionToolbar.kt 的 Swift 对照：直播弹幕操作条（复制内容、查看用户、举报；横向滚动、弹窗按锚点定位并支持翻转）。
enum LiveDanmakuToolbarAction: String, CaseIterable, Equatable {
    case copy = "COPY", profile = "PROFILE", report = "REPORT"
}

struct LiveDanmakuToolbarSpec: Equatable {
    var actions: [LiveDanmakuToolbarAction]
    var canCopyContent: Bool
    var canOpenProfile: Bool
    var canReport: Bool
    var horizontalScroll: Bool = true
    var popupFlipsAboveWhenNoSpaceBelow: Bool = true
}

func resolveLiveDanmakuToolbarSpec(content: String, userHash: String, mid: Int64) -> LiveDanmakuToolbarSpec {
    let hasContent = !content.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty
    let hasUser = !userHash.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty || mid > 0
    var actions: [LiveDanmakuToolbarAction] = []
    if hasContent { actions.append(.copy) }
    if hasUser { actions.append(.profile) }
    if hasUser { actions.append(.report) }
    return LiveDanmakuToolbarSpec(actions: actions, canCopyContent: hasContent, canOpenProfile: hasUser, canReport: hasUser)
}

func resolveLiveDanmakuToolbarPopupAnchor(anchorBottom: Float, popupHeight: Float, containerBottom: Float) -> Float {
    if anchorBottom + popupHeight <= containerBottom { return anchorBottom }
    return max(anchorBottom - popupHeight, 0)
}