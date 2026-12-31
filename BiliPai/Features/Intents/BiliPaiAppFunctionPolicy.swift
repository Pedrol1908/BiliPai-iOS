import Foundation

/// 上游 BiliPaiAppFunctionPolicy.kt 的 Swift 对照：App 功能请求解析、隐私检查与结果模型。
enum BiliPaiAppFunctionAction: Equatable {
    case searchContent(String)
    case openWatchLater
    case resumeBackgroundAudio
    case queryTodayBangumi

    var requiresPrivacyCheck: Bool {
        switch self {
        case .openWatchLater, .resumeBackgroundAudio: return true
        case .searchContent, .queryTodayBangumi: return false
        }
    }
}

enum BiliPaiAppFunctionParseResult: Equatable {
    case valid(BiliPaiAppFunctionAction)
    case unknownFunction(String)
    case invalidArgument(String)
}

enum BiliPaiAppFunctionError: Error {
    case invalidArgument
    case privacyDenied
    case callerCancelled
    case timedOut
}

enum AppFunctionDeliveryGate: Equatable {
    case deliver, cancelled, privacyDenied
}

struct WatchLaterFunctionOutcome: Equatable {
    let summary: String
    let items: [String]
    let pageOpened: Bool
    let previewStatus: String
}

struct ResumeAudioFunctionOutcome: Equatable {
    let summary: String
    let title: String
    let playbackState: String
}

final class SingleShotAppFunctionDispatcher<ResultType, ErrorType> {
    private let lock = NSLock()
    private var completed = false
    private let onResult: (ResultType) -> Void
    private let onError: (ErrorType) -> Void

    init(onResult: @escaping (ResultType) -> Void, onError: @escaping (ErrorType) -> Void) {
        self.onResult = onResult
        self.onError = onError
    }

    var isCompleted: Bool {
        lock.lock(); defer { lock.unlock() }
        return completed
    }

    @discardableResult
    func deliverResult(_ result: ResultType) -> Bool {
        lock.lock()
        if completed { lock.unlock(); return false }
        completed = true
        lock.unlock()
        onResult(result)
        return true
    }

    @discardableResult
    func deliverError(_ error: ErrorType) -> Bool {
        lock.lock()
        if completed { lock.unlock(); return false }
        completed = true
        lock.unlock()
        onError(error)
        return true
    }
}

enum BiliPaiAppFunctionPolicy {
    static let searchContentID = "com.android.purebilibili.search_content"
    static let openWatchLaterID = "com.android.purebilibili.open_watch_later"
    static let resumeAudioID = "com.android.purebilibili.resume_background_audio"
    static let queryTodayBangumiID = "com.android.purebilibili.query_today_bangumi"

    static func validateCallerPackage(_ callingPackage: String?) -> Bool {
        guard let callingPackage else { return false }
        return !callingPackage.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty
    }

    static func parseRequest(functionId: String, queryParam: String?) -> BiliPaiAppFunctionParseResult {
        switch functionId.trimmingCharacters(in: .whitespacesAndNewlines) {
        case searchContentID:
            let cleanQuery = (queryParam ?? "").trimmingCharacters(in: .whitespacesAndNewlines)
            guard !cleanQuery.isEmpty else {
                return .invalidArgument("缺少搜索关键词参数 query")
            }
            return .valid(.searchContent(String(cleanQuery.prefix(100))))
        case openWatchLaterID:
            return .valid(.openWatchLater)
        case resumeAudioID:
            return .valid(.resumeBackgroundAudio)
        case queryTodayBangumiID:
            return .valid(.queryTodayBangumi)
        default:
            return .unknownFunction(functionId)
        }
    }

    static func evaluateDeliveryGate(callerCancelled: Bool, requiresPrivacyCheck: Bool, privacyProtectedNow: Bool, sameAccountSession: Bool = true) -> AppFunctionDeliveryGate {
        if callerCancelled { return .cancelled }
        if requiresPrivacyCheck && (!sameAccountSession || privacyProtectedNow) { return .privacyDenied }
        return .deliver
    }

    static func buildWatchLaterOutcome(isLoggedIn: Bool, previewItems: [String]?) -> WatchLaterFunctionOutcome {
        if !isLoggedIn {
            return WatchLaterFunctionOutcome(summary: "已打开稍后再看", items: [], pageOpened: true, previewStatus: "not_logged_in")
        }
        guard let previewItems else {
            return WatchLaterFunctionOutcome(summary: "已打开稍后再看（预览暂不可用）", items: [], pageOpened: true, previewStatus: "failed")
        }
        let items = Array(previewItems.filter { !$0.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty }.prefix(5))
        if items.isEmpty {
            return WatchLaterFunctionOutcome(summary: "已打开稍后再看", items: [], pageOpened: true, previewStatus: "empty")
        }
        return WatchLaterFunctionOutcome(summary: "已打开稍后再看，包含 \(items.count) 条最新待看内容", items: items, pageOpened: true, previewStatus: "ok")
    }

    static func buildResumeAudioOutcome(title: String, isPlayingNow: Bool) -> ResumeAudioFunctionOutcome {
        let cleanTitle = title.trimmingCharacters(in: .whitespacesAndNewlines)
        let state = isPlayingNow ? "playing" : "play_dispatched"
        let summary = isPlayingNow ? "已开始后台听视频续播：\(cleanTitle)" : "已发送后台听视频续播指令：\(cleanTitle)"
        return ResumeAudioFunctionOutcome(summary: summary, title: cleanTitle, playbackState: state)
    }
}
