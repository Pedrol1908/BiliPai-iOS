import Foundation

/// 上游 aicu/AicuViewModel.kt 的 Swift 对照：AICU 状态机（同意状态 CHECKING/REQUIRED/ACCEPTED/ERROR、加载状态 IDLE..ERROR、倒计时、分类与筛选、超时重试）。
enum AicuConsentState: String, Equatable { case checking = "CHECKING", required = "REQUIRED", accepted = "ACCEPTED", error = "ERROR" }
enum AicuLoadState: String, Equatable { case idle = "IDLE", queuing = "QUEUING", loading = "LOADING", content = "CONTENT", empty = "EMPTY", error = "ERROR" }

struct AicuUiStateSpec: Equatable {
    var uid: String
    var category: String
    var consent: AicuConsentState
    var consentSeconds: Int = 5
    var savingConsent: Bool = false
    var consentError: String? = nil
    var loadState: AicuLoadState = .idle
    var hasMore: Bool = false
    var error: String? = nil
}

func canLoadAicuContent(consent: AicuConsentState, loadState: AicuLoadState) -> Bool {
    consent == .accepted && loadState != .loading && loadState != .queuing
}

func resolveAicuLoadStateAfterResult(itemCount: Int, failed: Bool) -> AicuLoadState {
    if failed { return .error }
    return itemCount > 0 ? .content : .empty
}

func shouldRetryAicuOnSocketTimeout(error: String) -> Bool { error.lowercased().contains("timeout") || error.contains("超时") }