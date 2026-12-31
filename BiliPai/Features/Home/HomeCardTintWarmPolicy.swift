import Foundation

/// 上游 home/components/cards/HomeCardTintWarm.kt 的 Swift 对照：预取成功后取色预热的 90ms 静默等待与空键/空 URL 门控。
let HOME_CARD_TINT_WARM_SETTLE_MS: Int64 = 90

func shouldWarmHomeCardCoverTint(cacheKey: String, coverUrl: String) -> Bool {
    !cacheKey.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty && !coverUrl.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty
}

func shouldContinueHomeCardTintWarm(isCurrent: Bool) -> Bool {
    isCurrent
}

func resolveHomeCardTintWarmSettleMs(_ settleMillis: Int64) -> Int64 {
    max(settleMillis, 0)
}