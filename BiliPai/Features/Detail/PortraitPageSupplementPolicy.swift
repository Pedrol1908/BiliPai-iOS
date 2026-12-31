import Foundation

/// 上游 video/ui/pager/PortraitPageSupplement.kt 的 Swift 对照：竖屏页按需加载 PlayerInfo 与热度曲线（活跃/共享状态/开关/有效 cid 门控）。
func shouldLoadPortraitPagePlayerInfo(active: Bool, hasSharedState: Bool, cid: Int64, hasValue: Bool) -> Bool {
    active && !hasSharedState && cid > 0 && !hasValue
}

func shouldLoadPortraitPageHeatmap(active: Bool, hasSharedState: Bool, enabled: Bool, cid: Int64, durationMs: Int64) -> Bool {
    active && !hasSharedState && enabled && cid > 0 && durationMs > 0
}

func shouldFallbackPortraitHeatmapToDensity(officialValuesEmpty: Bool, durationMs: Int64) -> Bool {
    officialValuesEmpty && durationMs > 0
}