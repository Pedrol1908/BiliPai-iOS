import Foundation

/// 上游 CommonListVideoNavigationPolicy.kt 的 Swift 对照：通用列表视频点击导航请求解析。
struct CommonListVideoNavigationRequest: Equatable {
    let lookupKey: String
    let bvid: String
    let cid: Int64
    let coverUrl: String
    let isVertical: Bool
}

enum CommonListVideoNavigationPolicy {
    static func resolveRequest(video: FeedItem, fallbackLookupKey: String? = nil, cachedVertical: Bool? = nil) -> CommonListVideoNavigationRequest? {
        let normalizedBvid = (video.bvid ?? "").trimmingCharacters(in: .whitespacesAndNewlines)
        let fallback = (fallbackLookupKey ?? "").trimmingCharacters(in: .whitespacesAndNewlines)
        let lookupKey = normalizedBvid.isEmpty ? fallback : normalizedBvid
        if lookupKey.isEmpty { return nil }
        return CommonListVideoNavigationRequest(lookupKey: lookupKey, bvid: normalizedBvid, cid: Int64(video.cid?.value ?? 0), coverUrl: video.pic ?? "", isVertical: cachedVertical ?? false)
    }
}