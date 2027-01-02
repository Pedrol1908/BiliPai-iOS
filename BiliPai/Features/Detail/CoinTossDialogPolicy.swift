import Foundation

/// 上游 video/ui/components/CoinTossDialog.kt 的 Swift 对照：投币对话框（1/2 枚选项、同时点赞勾选、余额与上限校验、确认载荷与分页）。
struct CoinTossDialogSpec: Equatable {
    var currentCoinCount: Int
    var userBalance: Double?
    var maxCoins: Int = 2
    var selectedCount: Int
    var alsoLike: Bool
    var canConfirm: Bool
    var errorMessage: String?
}

func resolveCoinTossDialogSpec(currentCoinCount: Int, userBalance: Double?, maxCoins: Int = 2, selectedCount: Int, alsoLike: Bool) -> CoinTossDialogSpec {
    let remaining = max(maxCoins - max(currentCoinCount, 0), 0)
    let balanceOk = userBalance.map { $0 >= Double(selectedCount) } ?? true
    let valid = selectedCount >= 1 && selectedCount <= remaining && balanceOk
    let message: String? = selectedCount > remaining ? "已达到该视频可投币上限" : (!balanceOk ? "硬币余额不足" : nil)
    return CoinTossDialogSpec(currentCoinCount: currentCoinCount, userBalance: userBalance, maxCoins: maxCoins, selectedCount: selectedCount, alsoLike: alsoLike, canConfirm: valid, errorMessage: message)
}

func resolveCoinTossConfirmPayload(count: Int, alsoLike: Bool) -> (count: Int, alsoLike: Bool) { (count, alsoLike) }