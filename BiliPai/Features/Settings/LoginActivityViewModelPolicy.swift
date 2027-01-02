import Foundation

/// 上游 settings/LoginActivityViewModel.kt 的 Swift 对照：登录活动（通用分栏 items/loading/error、设备/记录两栏互不阻塞加载、账号有效性+加载中门控、成功替换与失败回退文案「加载登录设备失败」/「加载登录记录失败」）。
struct LoginActivitySectionSpec<T: Equatable>: Equatable {
    var items: [T]? = nil
    var loading: Bool = false
    var error: String? = nil
}

struct LoginActivityUiStateSpec: Equatable {
    var identityMid: Int64 = 0
    var devices: LoginActivitySectionSpec<String> = LoginActivitySectionSpec()
    var records: LoginActivitySectionSpec<String> = LoginActivitySectionSpec()
}

func shouldLoadLoginActivitySectionSpec(isCurrentIdentity: Bool, identityMid: Int64, loading: Bool) -> Bool {
    isCurrentIdentity && identityMid > 0 && !loading
}

func resolveLoginActivityLoadStartSpec<T: Equatable>(_ section: LoginActivitySectionSpec<T>) -> LoginActivitySectionSpec<T> {
    var next = section
    next.loading = true
    next.error = nil
    return next
}

func resolveLoginActivityLoadSuccessSpec<T: Equatable>(items: [T]) -> LoginActivitySectionSpec<T> {
    LoginActivitySectionSpec(items: items, loading: false, error: nil)
}

func resolveLoginActivityLoadFailureSpec<T: Equatable>(_ section: LoginActivitySectionSpec<T>, errorMessage: String?, fallbackMessage: String) -> LoginActivitySectionSpec<T> {
    var next = section
    next.loading = false
    let trimmed = (errorMessage ?? "").trimmingCharacters(in: .whitespacesAndNewlines)
    next.error = trimmed.isEmpty ? fallbackMessage : errorMessage
    return next
}