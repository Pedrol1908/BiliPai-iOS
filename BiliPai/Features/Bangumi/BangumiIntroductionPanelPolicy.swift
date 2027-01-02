import Foundation

/// 上游 bangumi/ui/player/BangumiIntroductionPanel.kt 的 Swift 对照：番剧简介面板（可滚动介绍/详情标签、跟随播放进度、关闭按钮、返回处理与垂直优先翻页）。
struct BangumiIntroductionPanelSpec: Equatable {
    var visible: Bool
    var tabCount: Int
    var selectedTab: Int
    var usesVerticalPriorityPager: Bool = true
    var canClose: Bool = true
    var interceptsBackWhenVisible: Bool
    var remembersListPosition: Bool = true
}

func resolveBangumiIntroductionPanelSpec(visible: Bool, selectedTab: Int, tabCount: Int, hasIntroduction: Bool) -> BangumiIntroductionPanelSpec {
    let count = max(tabCount, 1)
    return BangumiIntroductionPanelSpec(visible: visible && hasIntroduction, tabCount: count, selectedTab: min(max(selectedTab, 0), count - 1), interceptsBackWhenVisible: visible && hasIntroduction)
}

func shouldDismissBangumiIntroductionPanelOnBack() -> Bool { true }