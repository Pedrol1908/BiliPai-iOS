import Foundation

/// 上游 TripleActionVisualStatePolicy.kt 的 Swift 对照：三连后的本地视觉状态。
struct TripleActionVisualState: Equatable {
    let isLiked: Bool
    let coinCount: Int
    let isFavorited: Bool
}

enum TripleActionVisualStatePolicy {
    static func shouldTreatCoinFailureAsAlreadyCoined(_ coinFailureMessage: String?) -> Bool {
        guard let message = coinFailureMessage else { return false }
        return message.contains("已投满") || message.contains("最多投")
    }

    static func resolveTripleActionVisualState(currentLiked: Bool, currentCoinCount: Int, currentFavorited: Bool, likeSuccess: Bool, coinSuccess: Bool, coinFailureMessage: String?, favoriteSuccess: Bool, attemptedCoinCount: Int = 2) -> TripleActionVisualState {
        let coinCount: Int
        if coinSuccess { coinCount = max(currentCoinCount, attemptedCoinCount) }
        else if shouldTreatCoinFailureAsAlreadyCoined(coinFailureMessage) { coinCount = max(currentCoinCount, attemptedCoinCount) }
        else { coinCount = currentCoinCount }
        return TripleActionVisualState(isLiked: currentLiked || likeSuccess, coinCount: coinCount, isFavorited: currentFavorited || favoriteSuccess)
    }
}