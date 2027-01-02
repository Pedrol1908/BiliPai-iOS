import Foundation

/// 上游 appfunctions/BiliPaiAppFunctionService.kt 的 Swift 对照：系统 AppFunctions 入口（调用方包名核验失败报 ERROR_DENIED 与 w15_af_privacy_denied；按 functionId+query 解析请求，未知功能 w15_af_unsupported_fmt、参数错误 INVALID_ARGUMENT；已取消直接 ERROR_CANCELLED 与 w15_af_cancelled；10s 超时 "执行 BiliPai 能力超时，请稍后重试"；隐私动作先等会话恢复、执行前与回传前双重复核账号并重查隐私锁；4 个动作：SearchContent 跳搜索并返回 w15_af_opened_search_fmt + pageOpened、OpenWatchLater 隐私拦截 w15_af_wl_privacy 后打开并取前 5 条标题、ResumeBackgroundAudio 双隐私检查 w15_af_audio_privacy 与无队列 w15_af_no_audio_queue、QueryTodayBangumi 取时间线 type=1/before=0/after=1 取前 8 条并给 w15_wgt_no_anime_today 或 w15_af_bangumi_updates_fmt；结果文档 namespace bilipai、schema BiliPaiFunctionResult、status ok、summary/items/附加键；单次回调且 completion 取消时补发取消错误）。
let APP_FUNCTION_TIMEOUT_MS = 10_000
let APP_FUNCTION_SEARCH_MIN_ITEMS = 0
let APP_FUNCTION_WATCH_LATER_PREVIEW_LIMIT = 5
let APP_FUNCTION_BANGUMI_MAX_ITEMS = 8
let APP_FUNCTION_RESULT_NAMESPACE = "bilipai"
let APP_FUNCTION_RESULT_SCHEMA = "BiliPaiFunctionResult"
let APP_FUNCTION_RESULT_STATUS_OK = "ok"
let APP_FUNCTION_ERR_PRIVACY_DENIED = "w15_af_privacy_denied"
let APP_FUNCTION_ERR_UNSUPPORTED_FMT = "w15_af_unsupported_fmt"
let APP_FUNCTION_ERR_CANCELLED = "w15_af_cancelled"
let APP_FUNCTION_ERR_EXEC = "w15_af_exec_err"
let APP_FUNCTION_ERR_WL_PRIVACY = "w15_af_wl_privacy"
let APP_FUNCTION_ERR_AUDIO_PRIVACY = "w15_af_audio_privacy"
let APP_FUNCTION_ERR_NO_AUDIO_QUEUE = "w15_af_no_audio_queue"
let APP_FUNCTION_MSG_OPENED_SEARCH_FMT = "w15_af_opened_search_fmt"
let APP_FUNCTION_MSG_BANGUMI_UPDATES_FMT = "w15_af_bangumi_updates_fmt"
let APP_FUNCTION_MSG_NO_ANIME_TODAY = "w15_wgt_no_anime_today"
let APP_FUNCTION_TIMEOUT_MESSAGE = "执行 BiliPai 能力超时，请稍后重试"

enum AppFunctionFailureKindSpec: String {
    case cancelledByCaller
    case timedOut
    case privacyDenied
    case unknownError
}

enum AppFunctionDeliveryGateSpec: String {
    case deliver = "DELIVER"
    case cancelled = "CANCELLED"
    case privacyDenied = "PRIVACY_DENIED"
}

enum BiliPaiAppFunctionActionKindSpec: String {
    case searchContent
    case openWatchLater
    case resumeBackgroundAudio
    case queryTodayBangumi
}

func shouldDenyAppFunctionCallerSpec(validCaller: Bool) -> Bool {
    !validCaller
}

func resolveAppFunctionParseOutcomeSpec(functionId: String, validAction: BiliPaiAppFunctionActionKindSpec?, unknownFunction: Bool, invalidReason: String?) -> String {
    if unknownFunction { return "unknownFunction" }
    if let _ = invalidReason { return "invalidArgument" }
    return validAction != nil ? "valid" : "invalidArgument"
}

func shouldAbortAppFunctionSpec(callerCancelled: Bool) -> Bool {
    callerCancelled
}

func resolveAppFunctionDeliveryGateSpec(callerCancelled: Bool, requiresPrivacyCheck: Bool, privacyProtectedNow: Bool, sameAccountSession: Bool) -> AppFunctionDeliveryGateSpec {
    if callerCancelled { return .cancelled }
    if requiresPrivacyCheck && privacyProtectedNow { return .privacyDenied }
    if !sameAccountSession { return .privacyDenied }
    return .deliver
}

func classifyAppFunctionFailureSpec(errorIsTimeout: Bool, errorIsPrivacy: Bool, callerCancelled: Bool) -> AppFunctionFailureKindSpec {
    if callerCancelled { return .cancelledByCaller }
    if errorIsTimeout { return .timedOut }
    if errorIsPrivacy { return .privacyDenied }
    return .unknownError
}

func resolveAppFunctionErrorCodeSpec(_ kind: AppFunctionFailureKindSpec) -> String {
    switch kind {
    case .cancelledByCaller: return "ERROR_CANCELLED"
    case .timedOut: return "ERROR_APP_UNKNOWN_ERROR"
    case .privacyDenied: return "ERROR_DENIED"
    case .unknownError: return "ERROR_APP_UNKNOWN_ERROR"
    }
}

func resolveAppFunctionErrorFallbackResourceSpec(_ kind: AppFunctionFailureKindSpec) -> String {
    switch kind {
    case .cancelledByCaller: return APP_FUNCTION_ERR_CANCELLED
    case .privacyDenied: return APP_FUNCTION_ERR_PRIVACY_DENIED
    case .timedOut, .unknownError: return APP_FUNCTION_ERR_EXEC
    }
}

func resolveAppFunctionResultExtraSpec(_ action: BiliPaiAppFunctionActionKindSpec) -> [String: String] {
    switch action {
    case .searchContent: return ["pageOpened": "true"]
    case .openWatchLater: return ["previewStatus": "previewStatus"]
    case .resumeBackgroundAudio: return ["playbackState": "playbackState"]
    case .queryTodayBangumi: return ["dataScope": "public"]
    }
}

func resolveAppFunctionWatchLaterPreviewLimitSpec(itemCount: Int) -> Int {
    min(itemCount, APP_FUNCTION_WATCH_LATER_PREVIEW_LIMIT)
}

func resolveAppFunctionBangumiItemsLimitSpec(itemCount: Int) -> Int {
    min(itemCount, APP_FUNCTION_BANGUMI_MAX_ITEMS)
}

func resolveAppFunctionBangumiSummarySpec(itemCount: Int, formatted: String, emptyText: String) -> String {
    itemCount == 0 ? emptyText : formatted
}

func resolveAppFunctionBangumiTimelineParamsSpec() -> (type: Int, before: Int, after: Int) {
    (1, 0, 1)
}

func shouldFailAppFunctionWatchLaterLoggedInSpec(isLoggedIn: Bool) -> Bool {
    !isLoggedIn
}

func resolveAppFunctionNavigateFlagsSpec() -> [String] {
    ["FLAG_ACTIVITY_NEW_TASK", "FLAG_ACTIVITY_SINGLE_TOP", "FLAG_ACTIVITY_CLEAR_TOP"]
}

func resolveAppFunctionResultDocIdSpec(functionId: String) -> String {
    functionId
}

func shouldSendAppFunctionCancelOnCompletionSpec(cancelledCause: Bool) -> Bool {
    cancelledCause
}

func resolveAppFunctionTimeoutBudgetMsSpec() -> Int {
    APP_FUNCTION_TIMEOUT_MS
}