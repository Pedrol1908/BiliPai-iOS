import Foundation

/// 上游 video/ui/overlay/BasDanmakuOverlay.kt 的 Swift 对照：BAS 高级弹幕覆盖层（按播放时间取目标、点击命中跳转链接、热预算降级与指针容差）。
struct BasDanmakuTargetSpec: Equatable {
    var id: String
    var startMs: Int64
    var endMs: Int64
    var text: String
    var linkUrl: String?
    var xFraction: Float
    var yFraction: Float
}

struct BasDanmakuOverlaySpec: Equatable {
    var activeTargets: [BasDanmakuTargetSpec]
    var isEnabled: Bool
    var thermalBudgetReduced: Bool
    var maxActiveTargets: Int
    var hitSlopDp: Float = 8
}

func resolveBasDanmakuOverlaySpec(targets: [BasDanmakuTargetSpec], positionMs: Int64, enabled: Bool, thermalBudgetReduced: Bool) -> BasDanmakuOverlaySpec {
    let active = enabled ? targets.filter { positionMs >= $0.startMs && positionMs < $0.endMs } : []
    let limit = thermalBudgetReduced ? 8 : 32
    return BasDanmakuOverlaySpec(activeTargets: Array(active.prefix(limit)), isEnabled: enabled, thermalBudgetReduced: thermalBudgetReduced, maxActiveTargets: limit)
}

func resolveBasDanmakuHitTarget(targets: [BasDanmakuTargetSpec], xFraction: Float, yFraction: Float, tolerance: Float) -> BasDanmakuTargetSpec? {
    targets.first { abs($0.xFraction - xFraction) <= tolerance && abs($0.yFraction - yFraction) <= tolerance }
}

func shouldOpenBasDanmakuLink(_ target: BasDanmakuTargetSpec) -> Bool {
    !(target.linkUrl?.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty ?? true)
}