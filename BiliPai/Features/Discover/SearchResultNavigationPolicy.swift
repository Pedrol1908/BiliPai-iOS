import Foundation

/// 上游 SearchResultNavigationPolicy.kt 的 Swift 对照：搜索结果卡片点击目标解析。
enum SearchResultNavigationTarget: Equatable {
    case video(bvid: String)
    case course(seasonId: Int64, epId: Int64)
    case web(url: String, title: String)
    case liveRoom(roomId: Int64, title: String, uname: String)
    case space(mid: Int64)
    case none
}

enum SearchResultNavigationPolicy {
    static func parseCourseSearchNavigationTarget(url: String) -> SearchResultNavigationTarget? {
        guard let target = CourseNavigationPolicy.parseCourseNavigation(url) else { return nil }
        return .course(seasonId: target.seasonId, epId: target.epId)
    }

    static func resolveVideoSearchNavigationTarget(bvid: String, contentType: String, navigationUrl: String, title: String, videoId: Int64 = 0, ownerName: String = "") -> SearchResultNavigationTarget {
        let normalizedBvid = bvid.trimmingCharacters(in: .whitespacesAndNewlines)
        if !normalizedBvid.isEmpty { return .video(bvid: normalizedBvid) }
        if contentType.lowercased() == "live_room" && videoId > 0 {
            let trimmedTitle = title.trimmingCharacters(in: .whitespacesAndNewlines)
            return .liveRoom(roomId: videoId, title: trimmedTitle.isEmpty ? ownerName : trimmedTitle, uname: ownerName)
        }
        let normalizedURL = navigationUrl.trimmingCharacters(in: .whitespacesAndNewlines)
        let isSupportedWebURL = normalizedURL.hasPrefix("https://") || normalizedURL.hasPrefix("http://")
        if contentType.lowercased() == "ketang" {
            if let course = parseCourseSearchNavigationTarget(url: normalizedURL) { return course }
            if isSupportedWebURL {
                let trimmedTitle = title.trimmingCharacters(in: .whitespacesAndNewlines)
                return .web(url: normalizedURL, title: trimmedTitle.isEmpty ? "课堂" : trimmedTitle)
            }
        }
        return .none
    }

    static func resolveLiveUserSearchNavigationTarget(roomId: Int64, uid: Int64, isLive: Bool, title: String, uname: String) -> SearchResultNavigationTarget {
        if isLive && roomId > 0 {
            let trimmedTitle = title.trimmingCharacters(in: .whitespacesAndNewlines)
            return .liveRoom(roomId: roomId, title: trimmedTitle.isEmpty ? uname : trimmedTitle, uname: uname)
        }
        if uid > 0 { return .space(mid: uid) }
        return .none
    }

    static func resolvePhotoSearchNavigationTarget() -> SearchResultNavigationTarget { .none }
}