import Foundation

/// 上游 settings/ExpandableThemeHomePreview.kt 的 Swift 对照：可展开主题首页预览（折叠/展开、点击或拖拽收起、返回键拦截处理、内容裁切与高度约束）。
struct ExpandableThemeHomePreviewSpec: Equatable {
    var expanded: Bool
    var collapsedHeightDp: Float
    var expandedHeightDp: Float
    var clipsContent: Bool = true
    var interceptsBackWhenExpanded: Bool
    var collapsesOnTapOutside: Bool = true
    var dragCollapseProgress: Float
}

func resolveExpandableThemeHomePreviewSpec(expanded: Bool, collapsedHeightDp: Float, expandedHeightDp: Float, dragOffsetPx: Float) -> ExpandableThemeHomePreviewSpec {
    let collapsed = max(collapsedHeightDp, 0)
    let expandedH = max(expandedHeightDp, collapsed)
    let progress: Float
    if expandedH > collapsed { progress = min(max(dragOffsetPx / (expandedH - collapsed), 0), 1) } else { progress = 0 }
    return ExpandableThemeHomePreviewSpec(expanded: expanded, collapsedHeightDp: collapsed, expandedHeightDp: expandedH, interceptsBackWhenExpanded: expanded, dragCollapseProgress: progress)
}

func resolveExpandableThemeHomePreviewHeight(_ spec: ExpandableThemeHomePreviewSpec) -> Float {
    spec.expanded ? spec.expandedHeightDp : spec.collapsedHeightDp
}

func shouldCollapseThemeHomePreviewOnBack(expanded: Bool) -> Bool { expanded }