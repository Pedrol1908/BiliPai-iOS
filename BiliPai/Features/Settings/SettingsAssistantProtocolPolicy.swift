import Foundation

/// 上游 settings/SettingsAssistantProtocol.kt 的 Swift 对照：设置助手协议（4 态回复、错误分类映射 HTTP/请求异常、10 轮保留 4 条批量裁剪的历史窗口与 12000 字符预算）。
let ASSISTANT_HISTORY_LIMIT = 10
let ASSISTANT_HISTORY_TRIM_BATCH = 4
let ASSISTANT_HISTORY_CHAR_BUDGET = 12_000
let ASSISTANT_MODELS_MAX_COUNT = 120

enum AssistantStatusSpec: String, Equatable, CaseIterable { case generating = "GENERATING", complete = "COMPLETE", stopped = "STOPPED", failed = "FAILED" }
enum AssistantChangePlanStatusSpec: String, Equatable, CaseIterable { case proposed = "PROPOSED", applied = "APPLIED", undone = "UNDONE" }
enum AssistantErrorKindSpec: String, Equatable, CaseIterable {
    case auth = "AUTH", rateLimit = "RATE_LIMIT", notFound = "NOT_FOUND", badRequest = "BAD_REQUEST", server = "SERVER", redirect = "REDIRECT", timeout = "TIMEOUT", emptyAnswer = "EMPTY_ANSWER", generic = "GENERIC"
}
enum AssistantConfigErrorKindSpec: String, Equatable, CaseIterable {
    case invalidUrl = "INVALID_URL", insecurePublicHttp = "INSECURE_PUBLIC_HTTP", emptyModel = "EMPTY_MODEL", emptyKey = "EMPTY_KEY", keystoreFailed = "KEYSTORE_FAILED"
}

func classifyAssistantHttpCode(_ code: Int) -> AssistantErrorKindSpec {
    switch code {
    case 401, 403: return .auth
    case 429: return .rateLimit
    case 404: return .notFound
    case 400, 422: return .badRequest
    case 300...399: return .redirect
    case 500...599: return .server
    default: return .generic
    }
}

func classifyAssistantErrorSpec(httpCode: Int? = nil, isEmptyAnswer: Bool = false, isTimeout: Bool = false) -> AssistantErrorKindSpec {
    if let code = httpCode { return classifyAssistantHttpCode(code) }
    if isEmptyAnswer { return .emptyAnswer }
    if isTimeout { return .timeout }
    return .generic
}

func filterAssistantHistoryForRequest(_ turns: [(question: String, answer: String, status: AssistantStatusSpec)], maxTurns: Int = ASSISTANT_HISTORY_LIMIT) -> [(question: String, answer: String)] {
    let recent = turns.filter { $0.status == .complete && !$0.answer.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty }.suffix(maxTurns)
    var budget = ASSISTANT_HISTORY_CHAR_BUDGET
    var kept: [(question: String, answer: String)] = []
    for turn in recent.reversed() {
        budget -= turn.question.count + turn.answer.count
        if budget < 0 { break }
        kept.append((question: turn.question, answer: turn.answer))
    }
    return kept.reversed()
}

func resolveAssistantModelsEndpointSpec(chatEndpoint: String) -> String? {
    let trimmed = chatEndpoint.trimmingCharacters(in: .whitespacesAndNewlines)
    guard let range = trimmed.range(of: "/chat/completions") else { return nil }
    return String(trimmed[..<range.lowerBound]) + "/models"
}

func clampAssistantModelCount(_ count: Int, maxCount: Int = ASSISTANT_MODELS_MAX_COUNT) -> Int { min(max(count, 0), max(maxCount, 1)) }