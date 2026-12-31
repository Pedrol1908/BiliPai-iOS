import Foundation

/// 上游 HomeImageWorkBudget.kt 的 Swift 对照：首页卡片辅助工作静默窗口（180ms）与可见封面立即恢复/辅助工作等待静止判定。
let HOME_CARD_AUXILIARY_WORK_SETTLE_MS: Int64 = 180

func resolveHomeCardAuxiliaryWorkAllowed(pageActive: Bool, isScrolling: Bool, visualWorkActive: Bool = true, settled: Bool) -> Bool {
    pageActive && visualWorkActive && !isScrolling && settled
}