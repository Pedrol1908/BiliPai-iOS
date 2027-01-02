import Foundation

/// 上游 home/HomeFeedPullToRefreshBox.kt 的 Swift 对照：顶部间距只在刷新容器重启作用域读取；指示器与 Miuix 容器共用间距，列表内容保持稳定插槽。
struct HomeFeedPullToRefreshConfig: Equatable {
    var indicatorTopInsetDp: Float
    var readsInsetInRestartScopeOnly: Bool = true
    var sharesInsetWithMiuixContainer: Bool = true
    var contentSlotStable: Bool = true
    var refetchOnTopInsetChange: Bool = false
}

func resolveHomeFeedPullToRefreshConfig(indicatorTopInsetDp: Float) -> HomeFeedPullToRefreshConfig {
    HomeFeedPullToRefreshConfig(indicatorTopInsetDp: max(indicatorTopInsetDp, 0))
}

/// 顶栏折叠导致的顶部间距变化由刷新容器读取，不使 Pager 页面重新执行。
func shouldRerunHomeFeedPagerOnInsetChange() -> Bool { false }

func shouldPassSharedInsetToIndicatorAndContainer(topInsetDp: Float) -> Float { max(topInsetDp, 0) }