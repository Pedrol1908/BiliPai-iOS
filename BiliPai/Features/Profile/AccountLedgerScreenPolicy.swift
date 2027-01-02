import Foundation

/// 上游 profile/AccountLedgerScreen.kt 的 Swift 对照：账号明细页（选中项随账号 mid/generation/初始类型重建、模型身份不匹配回退空状态、身份一致才自动加载选中分类、刷新按钮需已登录且该栏非加载中）。
func resolveAccountLedgerSelectedScopeKeySpec(mid: Int64?, generation: Int64, initialKind: String) -> String {
    "\(mid ?? 0):\(generation):\(initialKind)"
}

func shouldAutoLoadAccountLedgerSpec(rawStateIdentityMatchesCurrent: Bool) -> Bool {
    rawStateIdentityMatchesCurrent
}

func shouldEnableAccountLedgerRefreshSpec(identityMid: Int64?, sectionLoading: Bool) -> Bool {
    (identityMid ?? 0) > 0 && !sectionLoading
}

func shouldUseRawAccountLedgerStateSpec(rawStateIdentityMatchesCurrent: Bool) -> Bool {
    rawStateIdentityMatchesCurrent
}