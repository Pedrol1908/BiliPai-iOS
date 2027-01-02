import Foundation

/// 上游 dynamic/components/DynamicUserLiveBadge.kt 的 Swift 对照：动态作者直播中徽标（脉搏圆点动画、直播中标签、最小高度与内边距、无直播时不渲染）。
struct DynamicUserLiveBadgeSpec: Equatable {
    var visible: Bool
    var label: String = "直播中"
    var dotDiameterDp: Float = 6
    var minHeightDp: Float = 20
    var pulsesIndefinitely: Bool
    var pulseDurationMillis: Int = 1200
    var linearEasing: Bool = true
}

func resolveDynamicUserLiveBadgeSpec(isLive: Bool, roomId: Int64, componentMotionEnabled: Bool, reduceMotion: Bool) -> DynamicUserLiveBadgeSpec {
    let visible = isLive && roomId > 0
    return DynamicUserLiveBadgeSpec(visible: visible, pulsesIndefinitely: visible && componentMotionEnabled && !reduceMotion)
}

func shouldOpenLiveRoomFromDynamicBadge(isLive: Bool, roomId: Int64) -> Bool { isLive && roomId > 0 }