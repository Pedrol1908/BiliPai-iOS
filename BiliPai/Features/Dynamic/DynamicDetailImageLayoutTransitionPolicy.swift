import Foundation

/// 上游 dynamic/components/DynamicDetailImageLayoutTransition.kt 的 Swift 对照：动态详情图片布局切换（单图/多图网格间缩放淡入淡出、进度、圆角与降动效）。
struct DynamicDetailImageLayoutTransitionSpec: Equatable {
    var progress: Float
    var fromSingle: Bool
    var toSingle: Bool
    var scale: Float
    var alpha: Float
    var cornerRadiusDp: Float = 12
    var animates: Bool
}

func resolveDynamicDetailImageLayoutTransitionSpec(progress: Float, fromSingle: Bool, toSingle: Bool, componentMotionEnabled: Bool, reduceMotion: Bool) -> DynamicDetailImageLayoutTransitionSpec {
    let motion = componentMotionEnabled && !reduceMotion
    let p = motion ? min(max(progress, 0), 1) : 1
    return DynamicDetailImageLayoutTransitionSpec(progress: p, fromSingle: fromSingle, toSingle: toSingle, scale: 0.96 + 0.04 * p, alpha: p, animates: motion)
}

func shouldCrossfadeDynamicDetailImageLayout(fromSingle: Bool, toSingle: Bool) -> Bool { fromSingle != toSingle }