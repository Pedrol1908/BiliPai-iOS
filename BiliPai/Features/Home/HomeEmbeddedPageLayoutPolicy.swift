import Foundation

/// 上游 home/HomeEmbeddedPageLayout.kt 的 Swift 对照：嵌入页顶部内边距按折叠偏移与最小状态栏高度计算，在独立重启作用域读取。
func resolveHomeEmbeddedPageTopPaddingPx(expandedTopPaddingPx: Float, headerOffsetPx: Float, collapsedTabInsetPx: Float, minimumTopPaddingPx: Float) -> Float {
    let computed = expandedTopPaddingPx - max(headerOffsetPx, 0) + max(collapsedTabInsetPx, 0)
    return max(computed, max(minimumTopPaddingPx, 0))
}

/// 顶栏折叠只驱动重启作用域，不触碰 Pager 页面路由。
func shouldReadHomeEmbeddedTopPaddingInRestartScopeOnly() -> Bool { true }
func shouldRerunHomeEmbeddedPagerOnHeaderOffset() -> Bool { false }