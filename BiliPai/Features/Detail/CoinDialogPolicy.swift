import Foundation

/// 上游 video/ui/components/CoinDialog.kt 的 Swift 对照：投币数量合法性（1..剩余可投上限，不超过余额）、默认上限 2 与弹窗可见/内容键门控。
func canGiveCoins(count: Int, current: Int, cap: Int, balance: Double?) -> Bool {
    let remaining = max(cap - current, 0)
    if count < 1 || count > remaining { return false }
    if let balance = balance { return balance >= 0 && balance >= Double(count) }
    return true
}

struct CoinDialogPolicyState: Equatable {
    var visible: Bool = false
    var currentCoinCount: Int = 0
    var userBalance: Double? = nil
    var maxCoins: Int = 2
    var contentKey: String? = nil

    func canConfirm(count: Int) -> Bool { canGiveCoins(count: count, current: currentCoinCount, cap: maxCoins, balance: userBalance) }
}

func shouldRenderCoinDialog(visible: Bool) -> Bool { visible }