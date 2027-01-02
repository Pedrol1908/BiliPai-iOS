import Foundation

/// 上游 profile/AccountLedgerViewModel.kt 的 Swift 对照：账号明细（分栏空态/加载/错误默认、按 kind 读写 section、加载门控四条件、成功替换/失败保留并回退文案、账号切换重置）。
struct AccountLedgerSectionSpec: Equatable {
    var entries: [String]? = nil
    var loading: Bool = false
    var error: String? = nil
}

struct AccountLedgerStateSpec: Equatable {
    var identityMid: Int64 = 0
    var sections: [String: AccountLedgerSectionSpec] = [:]
}

func resolveAccountLedgerSectionSpec(_ state: AccountLedgerStateSpec, kind: String) -> AccountLedgerSectionSpec {
    state.sections[kind] ?? AccountLedgerSectionSpec()
}

func withAccountLedgerSectionSpec(_ state: AccountLedgerStateSpec, kind: String, section: AccountLedgerSectionSpec) -> AccountLedgerStateSpec {
    var next = state
    next.sections[kind] = section
    return next
}

func shouldLoadAccountLedgerSpec(isCurrentIdentity: Bool, identityMid: Int64, loading: Bool, hasEntries: Bool, refresh: Bool) -> Bool {
    if !isCurrentIdentity || identityMid <= 0 || loading { return false }
    if !refresh && hasEntries { return false }
    return true
}

func resolveAccountLedgerLoadStartSpec(_ section: AccountLedgerSectionSpec) -> AccountLedgerSectionSpec {
    var next = section
    next.loading = true
    next.error = nil
    return next
}

func resolveAccountLedgerLoadSuccessSpec(entries: [String]) -> AccountLedgerSectionSpec {
    AccountLedgerSectionSpec(entries: entries, loading: false, error: nil)
}

func resolveAccountLedgerLoadFailureSpec(_ section: AccountLedgerSectionSpec, errorMessage: String?) -> AccountLedgerSectionSpec {
    var next = section
    next.loading = false
    let trimmed = (errorMessage ?? "").trimmingCharacters(in: .whitespacesAndNewlines)
    next.error = trimmed.isEmpty ? "加载明细失败，请重试" : errorMessage
    return next
}