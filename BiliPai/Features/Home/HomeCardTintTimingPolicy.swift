import Foundation

/// 上游 HomeCardTintTimingPolicy.kt 的 Swift 对照：首页卡片跟随取色的渐入时长决策。
let HOME_CARD_TINT_SNAP_MS = 0
let HOME_CARD_TINT_LATE_ARRIVAL_MS = 140
let HOME_CARD_TINT_LIVE_CHANGE_MS = 350

enum HomeCardTintTimingPolicy {
    static func resolveCardTintAnimationMillis(isFirstColorForCard: Bool, motionAllowed: Bool) -> Int {
        if !motionAllowed { return HOME_CARD_TINT_SNAP_MS }
        if isFirstColorForCard { return HOME_CARD_TINT_LATE_ARRIVAL_MS }
        return HOME_CARD_TINT_LIVE_CHANGE_MS
    }
}