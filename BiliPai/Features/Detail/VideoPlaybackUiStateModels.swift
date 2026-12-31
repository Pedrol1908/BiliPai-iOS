import Foundation

/// 上游 video/viewmodel/VideoPlaybackUiState.kt 的 Swift 对照：播放 UI 状态（加载/成功/错误）、相关推荐加载状态与 CDN 线路摘要。
enum RelatedLoadState: String, Equatable {
    case loading = "LOADING"
    case ready = "READY"
    case failed = "FAILED"
}

struct VideoPlaybackLoadingState: Equatable {
    var retryAttempt: Int = 0
    var maxAttempts: Int = 4
    var message: String = "加载中..."

    static let initial = VideoPlaybackLoadingState()
}

struct VideoPlaybackSuccessSummary: Equatable {
    var playUrl: String
    var audioUrl: String? = nil
    var relatedCount: Int = 0
    var relatedLoadState: RelatedLoadState = .ready
    var currentQuality: Int = 64
    var startPosition: Int64 = 0
    var currentCdnIndex: Int = 0
    var allVideoUrls: [String] = []
    var allAudioUrls: [String] = []
    var isLiked: Bool = false
    var isFavorited: Bool = false
    var isFollowing: Bool = false
    var isInWatchLater: Bool = false
    var coinCount: Int = 0
    var mediaSourceFailed: Bool = false

    var cdnCount: Int { max(allVideoUrls.count, 1) }
    var currentCdnLabel: String { "线路\(currentCdnIndex + 1)" }
}

struct VideoPlaybackErrorSummary: Equatable {
    var errorMessage: String
    var canRetry: Bool = true
    var mediaSourceRefreshFailed: Bool = false
}

enum VideoPlaybackUiState: Equatable {
    case loading(VideoPlaybackLoadingState)
    case success(VideoPlaybackSuccessSummary)
    case error(VideoPlaybackErrorSummary)

    static let initial = VideoPlaybackUiState.loading(.initial)

    var relatedLoadState: RelatedLoadState? {
        switch self {
        case .loading: return .loading
        case .success(let summary): return summary.relatedLoadState
        case .error: return .failed
        }
    }

    var canRetry: Bool {
        switch self {
        case .error(let error): return error.canRetry
        default: return false
        }
    }
}