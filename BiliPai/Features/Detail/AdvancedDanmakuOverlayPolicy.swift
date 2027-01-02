import Foundation

/// 上游 video/ui/overlay/AdvancedDanmakuOverlay.kt 的 Swift 对照：高级弹幕（Mode 7）覆盖层（仅成员/数量变化触发重组，位移在图层内读媒体时间；热预算降级）。
struct AdvancedDanmakuOverlaySpec: Equatable {
    var itemCount: Int
    var opacity: Float
    var fontScale: Float
    var readsMediaTimeInLayer: Bool = true
    var recomposesPerFrame: Bool = false
    var thermalBudgetReduced: Bool
    var maxConcurrentItems: Int
}

func resolveAdvancedDanmakuOverlaySpec(itemCount: Int, opacity: Float, fontScale: Float, thermalBudgetReduced: Bool) -> AdvancedDanmakuOverlaySpec {
    let clampedOpacity = min(max(opacity.isFinite ? opacity : 1, 0), 1)
    let clampedScale = min(max(fontScale.isFinite ? fontScale : 1, 0.5), 2)
    return AdvancedDanmakuOverlaySpec(itemCount: max(itemCount, 0), opacity: clampedOpacity, fontScale: clampedScale, thermalBudgetReduced: thermalBudgetReduced, maxConcurrentItems: thermalBudgetReduced ? 24 : 96)
}

func shouldRecomposeAdvancedDanmakuForPositionChanges() -> Bool { false }
func shouldDropAdvancedDanmakuOverLimit(activeCount: Int, limit: Int) -> Bool { activeCount >= limit }