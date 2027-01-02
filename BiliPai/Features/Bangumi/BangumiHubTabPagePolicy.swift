import Foundation

/// 上游 bangumi/HomeBangumiTabPage.kt 的 Swift 对照：首页番剧 Tab 页（状态栏内边距消费、顶栏高度、标签指示位置与消息提示挂载）。
struct HomeBangumiTabPageSpec: Equatable {
    var consumesStatusBarInsets: Bool = true
    var topBarHeightDp: Float
    var tabCount: Int
    var selectedTab: Int
    var showsSnackbarHost: Bool = true
    var contentPaddingTopDp: Float
}

func resolveHomeBangumiTabPageSpec(statusBarHeightDp: Float, topBarHeightDp: Float, tabCount: Int, selectedTab: Int) -> HomeBangumiTabPageSpec {
    let count = max(tabCount, 1)
    return HomeBangumiTabPageSpec(topBarHeightDp: max(topBarHeightDp, 0), tabCount: count, selectedTab: min(max(selectedTab, 0), count - 1), contentPaddingTopDp: max(statusBarHeightDp, 0) + max(topBarHeightDp, 0))
}

func resolveBangumiTabIndicatorFraction(selectedTab: Int, tabCount: Int) -> Float {
    guard tabCount > 0 else { return 0 }
    return (Float(min(max(selectedTab, 0), tabCount - 1)) + 0.5) / Float(tabCount)
}