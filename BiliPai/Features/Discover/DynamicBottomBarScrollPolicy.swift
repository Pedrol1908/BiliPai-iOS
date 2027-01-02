import Foundation

/// 上游 dynamic/DynamicBottomBarScrollPolicy.kt 与 core BottomBarScrollHidePolicy.kt 的 Swift 对照：列表底栏向下滚动隐藏、近顶显示与反转重新累计。
let DYNAMIC_BOTTOM_BAR_TOP_REVEAL_PX: Float = 100
let DYNAMIC_BOTTOM_BAR_DIRECTION_THRESHOLD_PX: Float = 48

struct DynamicBottomBarScrollState: Equatable {
    var accumulatedY: Float = 0
}

enum DynamicBottomBarScrollIntent: String, Equatable {
    case show = "SHOW"
    case hide = "HIDE"
}

struct DynamicBottomBarScrollUpdate: Equatable {
    var state: DynamicBottomBarScrollState
    var intent: DynamicBottomBarScrollIntent?
}

/// 仅 SCROLL_HIDE 模式启用；其余模式由应用壳决定显隐，子页只维护滚动偏移。
func shouldAutoCollapseDynamicBottomBar(visibilityMode: String) -> Bool {
    visibilityMode == "SCROLL_HIDE"
}

/// 正 y 表示向上滚回顶部，负 y 表示向下浏览；方向反转后重新累计，避免一次抖动立刻翻转显隐。
func reduceDynamicBottomBarScrollDelta(previousState: DynamicBottomBarScrollState, deltaY: Float, isAtTop: Bool, thresholdPx: Float = DYNAMIC_BOTTOM_BAR_DIRECTION_THRESHOLD_PX) -> DynamicBottomBarScrollUpdate {
    if isAtTop {
        return DynamicBottomBarScrollUpdate(state: DynamicBottomBarScrollState(accumulatedY: 0), intent: .show)
    }
    if deltaY == 0 {
        return DynamicBottomBarScrollUpdate(state: previousState, intent: nil)
    }
    let previousAccumulated = previousState.accumulatedY
    let accumulated: Float
    if previousAccumulated == 0 || (previousAccumulated > 0) == (deltaY > 0) {
        accumulated = previousAccumulated + deltaY
    } else {
        accumulated = deltaY
    }
    let safeThreshold = abs(thresholdPx)
    if accumulated <= -safeThreshold {
        return DynamicBottomBarScrollUpdate(state: DynamicBottomBarScrollState(accumulatedY: 0), intent: .hide)
    }
    if accumulated >= safeThreshold {
        return DynamicBottomBarScrollUpdate(state: DynamicBottomBarScrollState(accumulatedY: 0), intent: .show)
    }
    return DynamicBottomBarScrollUpdate(state: DynamicBottomBarScrollState(accumulatedY: accumulated), intent: nil)
}

let DYNAMIC_BOTTOM_BAR_AVOIDANCE_HEIGHT_DP: Float = 76
