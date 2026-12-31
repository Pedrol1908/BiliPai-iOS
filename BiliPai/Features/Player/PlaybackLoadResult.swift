import Foundation

/// 上游 video/playback/loader/PlaybackLoadResult.kt 的 Swift 对照：加载结果与请求/缓存进度的组合映射。
enum PlaybackLoadResult: Equatable {
    case success(request: PlaybackRequest, cachedPositionMs: Int64, serverPositionMs: Int64?)
    case error(request: PlaybackRequest, cachedPositionMs: Int64, errorMessage: String, canRetry: Bool)

    var request: PlaybackRequest {
        switch self {
        case .success(let request, _, _): return request
        case .error(let request, _, _, _): return request
        }
    }

    var cachedPositionMs: Int64 {
        switch self {
        case .success(_, let cachedPositionMs, _): return cachedPositionMs
        case .error(_, let cachedPositionMs, _, _): return cachedPositionMs
        }
    }

    static func from(request: PlaybackRequest, cachedPositionMs: Int64, succeeded: Bool, serverPositionMs: Int64?, errorMessage: String = "", canRetry: Bool = false) -> PlaybackLoadResult {
        if succeeded {
            let resolvedPosition: Int64
            if request.ignoreSavedProgress {
                resolvedPosition = 0
            } else if let server = serverPositionMs {
                resolvedPosition = max(server, 0)
            } else {
                resolvedPosition = cachedPositionMs
            }
            return .success(request: request, cachedPositionMs: resolvedPosition, serverPositionMs: serverPositionMs)
        }
        return .error(request: request, cachedPositionMs: cachedPositionMs, errorMessage: errorMessage, canRetry: canRetry)
    }
}