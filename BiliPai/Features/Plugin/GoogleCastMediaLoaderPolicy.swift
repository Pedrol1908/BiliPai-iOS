import Foundation

/// 上游 plugin/googlecast/GoogleCastMediaLoader.kt 的 Swift 对照：投屏媒体元数据与加载请求（默认标题 BiliPai Video、副标题为空时不传；会话等待 10s、100ms 轮询；默认 video/mp4）。
let GOOGLE_CAST_DEFAULT_CONTENT_TYPE = "video/mp4"
let GOOGLE_CAST_FALLBACK_TITLE = "BiliPai Video"
let GOOGLE_CAST_SESSION_TIMEOUT_MS: Int64 = 10000
let GOOGLE_CAST_SESSION_POLL_INTERVAL_MS: Int64 = 100

struct GoogleCastMediaMetadataPolicy: Equatable {
    var title: String
    var subtitle: String?
}

func resolveGoogleCastMediaMetadata(title: String, creator: String) -> GoogleCastMediaMetadataPolicy {
    let t = title.trimmingCharacters(in: .whitespacesAndNewlines)
    let c = creator.trimmingCharacters(in: .whitespacesAndNewlines)
    return GoogleCastMediaMetadataPolicy(title: t.isEmpty ? GOOGLE_CAST_FALLBACK_TITLE : t, subtitle: c.isEmpty ? nil : c)
}

func shouldContinueWaitingForCastSession(sessionExists: Bool, remoteClientReady: Bool, elapsedMs: Int64, timeoutMs: Int64 = GOOGLE_CAST_SESSION_TIMEOUT_MS) -> Bool {
    elapsedMs < timeoutMs && (!sessionExists || !remoteClientReady)
}

struct GoogleCastMediaLoadRequest: Equatable {
    var contentUrl: String
    var contentType: String = GOOGLE_CAST_DEFAULT_CONTENT_TYPE
    var title: String
    var subtitle: String?
    var autoplay: Bool = true
    var currentTimeSeconds: Double = 0
}

func resolveGoogleCastMediaLoadRequest(contentUrl: String, title: String, creator: String, autoplay: Bool = true, currentTimeSeconds: Double = 0) -> GoogleCastMediaLoadRequest? {
    let url = contentUrl.trimmingCharacters(in: .whitespacesAndNewlines)
    if url.isEmpty { return nil }
    let meta = resolveGoogleCastMediaMetadata(title: title, creator: creator)
    return GoogleCastMediaLoadRequest(contentUrl: url, title: meta.title, subtitle: meta.subtitle, autoplay: autoplay, currentTimeSeconds: max(currentTimeSeconds, 0))
}