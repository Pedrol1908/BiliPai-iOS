import Foundation

/// 上游 HomeNotInterestedPolicy.kt 的 Swift 对照：不感兴趣动作/撤销恢复/反馈关键词提取与本地过滤。
struct HomeFeedbackEvent: Equatable {
    let message: String
    var undoTokenId: Int64? = nil
}

enum HomeNotInterestedLocalAction: Equatable {
    case videoOnly, creator, category, similarContent
}

struct HomeNotInterestedReason: Equatable {
    var type: Int = 0
    var id: Int = 0
    var name: String = ""
    var localAction: HomeNotInterestedLocalAction = .videoOnly
}

struct HomeNotInterestedVideo: Equatable {
    var bvid: String = ""
    var title: String = ""
    var tname: String = ""
    var ownerMid: Int64 = 0
    var ownerName: String = ""
    var ownerFace: String = ""
    var remoteReasons: [HomeNotInterestedReason] = []
}

struct HomeNotInterestedAction: Equatable {
    let bvid: String
    let shouldBlockCreator: Bool
    let shouldSyncCreatorToBilibiliBlockedList: Bool
    let creatorMid: Int64
    let creatorName: String
    let creatorFace: String
    let keywords: Set<String>
}

struct HomeNotInterestedVisualTransition: Equatable {
    let shouldStartDissolve: Bool
    let shouldRemoveImmediately: Bool
}

struct HomeNotInterestedUndoRecord: Equatable {
    let tokenId: Int64
    let accountKey: String
    let category: HomeCategory
    let video: HomeNotInterestedVideo
    let originalIndex: Int
    let action: HomeNotInterestedAction
    let addedBvid: Bool
    let addedCreatorMid: Bool
    let addedKeywords: Set<String>
}

enum HomeNotInterestedPolicy {
    static func restoreVideoAfterNotInterestedUndo(videos: [HomeNotInterestedVideo], video: HomeNotInterestedVideo, originalIndex: Int) -> [HomeNotInterestedVideo] {
        let normalizedBvid = video.bvid.trimmingCharacters(in: .whitespacesAndNewlines)
        if !normalizedBvid.isEmpty && videos.contains(where: { $0.bvid.trimmingCharacters(in: .whitespacesAndNewlines) == normalizedBvid }) { return videos }
        let insertIndex = min(max(originalIndex, 0), videos.count)
        var result = Array(videos[..<insertIndex])
        result.append(video)
        result.append(contentsOf: videos[insertIndex...])
        return result
    }

    static func resolveHomeNotInterestedVisualTransition(isFeedbackRecorded: Bool, isDissolveAnimationAvailable: Bool) -> HomeNotInterestedVisualTransition {
        HomeNotInterestedVisualTransition(shouldStartDissolve: isFeedbackRecorded && isDissolveAnimationAvailable, shouldRemoveImmediately: isFeedbackRecorded && !isDissolveAnimationAvailable)
    }

    static func resolveHomeNotInterestedAction(video: HomeNotInterestedVideo, reason: HomeNotInterestedReason) -> HomeNotInterestedAction {
        let creatorMid = video.ownerMid
        let shouldBlockCreator = reason.localAction == .creator && creatorMid > 0
        var creatorName = video.ownerName.trimmingCharacters(in: .whitespacesAndNewlines)
        if creatorName.isEmpty && creatorMid > 0 { creatorName = "UP主" + String(creatorMid) }
        return HomeNotInterestedAction(bvid: video.bvid, shouldBlockCreator: shouldBlockCreator, shouldSyncCreatorToBilibiliBlockedList: shouldBlockCreator, creatorMid: creatorMid, creatorName: creatorName, creatorFace: video.ownerFace, keywords: resolveHomeNotInterestedKeywords(video: video, reason: reason))
    }

    static func resolveDefaultHomeNotInterestedReason() -> HomeNotInterestedReason {
        HomeNotInterestedReason(name: "这个内容", localAction: .videoOnly)
    }

    static func resolveHomeNotInterestedReasons(video: HomeNotInterestedVideo) -> [HomeNotInterestedReason] {
        var seen = Set<String>()
        let remote = video.remoteReasons.filter { !$0.name.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty }.filter { seen.insert("\($0.type)#\($0.id)").inserted }
        if !remote.isEmpty { return remote }
        var result: [HomeNotInterestedReason] = [resolveDefaultHomeNotInterestedReason()]
        if video.ownerMid > 0 {
            let name = video.ownerName.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty ? String(video.ownerMid) : video.ownerName
            result.append(HomeNotInterestedReason(name: "UP主：" + name, localAction: .creator))
        }
        if !video.tname.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty {
            result.append(HomeNotInterestedReason(name: "分区：" + video.tname, localAction: .category))
        }
        result.append(HomeNotInterestedReason(name: "推荐过", localAction: .videoOnly))
        return result
    }

    private static func resolveHomeNotInterestedKeywords(video: HomeNotInterestedVideo, reason: HomeNotInterestedReason) -> Set<String> {
        switch reason.localAction {
        case .category:
            var keyword = reason.name
            if let colon = keyword.firstIndex(of: ":") { keyword = String(keyword[keyword.index(after: colon)...]) }
            if let colon = keyword.firstIndex(of: "：") { keyword = String(keyword[keyword.index(after: colon)...]) }
            let values = [keyword.trimmingCharacters(in: .whitespacesAndNewlines), video.tname.trimmingCharacters(in: .whitespacesAndNewlines)].filter { !$0.isEmpty }
            return Set(values)
        case .similarContent: return extractHomeFeedbackKeywords(video.title)
        case .videoOnly, .creator: return []
        }
    }

    private static let stopWords: Set<String> = ["视频", "合集", "最新", "一个", "我们", "你们", "今天", "真的", "这个"]

    static func extractHomeFeedbackKeywords(_ title: String) -> Set<String> {
        if title.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty { return [] }
        let normalized = title.lowercased()
        var result = Set<String>()
        if let zhRegex = try? NSRegularExpression(pattern: "[\\u4e00-\\u9fa5]{2,6}") {
            let ns = normalized as NSString
            var count = 0
            for match in zhRegex.matches(in: normalized, range: NSRange(location: 0, length: ns.length)) {
                if count >= 6 { break }
                let token = ns.substring(with: match.range)
                if !stopWords.contains(token) { result.insert(token); count += 1 }
            }
        }
        if let enRegex = try? NSRegularExpression(pattern: "[a-z0-9]{3,}") {
            let ns = normalized as NSString
            var count = 0
            for match in enRegex.matches(in: normalized, range: NSRange(location: 0, length: ns.length)) {
                if count >= 4 { break }
                result.insert(ns.substring(with: match.range)); count += 1
            }
        }
        return result
    }

    private static func matchesDislikedPartition(tname: String, dislikedKeywords: Set<String>) -> Bool {
        let partition = tname.trimmingCharacters(in: .whitespacesAndNewlines).lowercased()
        if partition.isEmpty || dislikedKeywords.isEmpty { return false }
        return dislikedKeywords.contains { keyword in
            partition == keyword || (keyword.count >= 2 && partition.contains(keyword)) || (partition.count >= 2 && keyword.contains(partition))
        }
    }

    private static func shouldFilterByDislikedKeywords(title: String, dislikedKeywords: Set<String>) -> Bool {
        if title.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty || dislikedKeywords.isEmpty { return false }
        let normalizedTitle = title.lowercased()
        let hits = dislikedKeywords.filter { normalizedTitle.contains($0) }
        if hits.isEmpty { return false }
        return hits.contains(where: { $0.count >= 4 }) || hits.count >= 2
    }

    static func filterHomeVideosByNotInterestedFeedback(videos: [HomeNotInterestedVideo], dislikedBvids: Set<String> = [], dislikedCreatorMids: Set<Int64> = [], dislikedKeywords: Set<String> = []) -> [HomeNotInterestedVideo] {
        if videos.isEmpty { return videos }
        let normalizedBvids = Set(dislikedBvids.map { $0.trimmingCharacters(in: .whitespacesAndNewlines) }.filter { !$0.isEmpty })
        let normalizedCreators = Set(dislikedCreatorMids.filter { $0 > 0 })
        let normalizedKeywords = Set(dislikedKeywords.map { $0.trimmingCharacters(in: .whitespacesAndNewlines).lowercased() }.filter { $0.count >= 2 })
        if normalizedBvids.isEmpty && normalizedCreators.isEmpty && normalizedKeywords.isEmpty { return videos }
        return videos.filter { video in
            let bvid = video.bvid.trimmingCharacters(in: .whitespacesAndNewlines)
            return (bvid.isEmpty || !normalizedBvids.contains(bvid)) && !normalizedCreators.contains(video.ownerMid) && !matchesDislikedPartition(tname: video.tname, dislikedKeywords: normalizedKeywords) && !shouldFilterByDislikedKeywords(title: video.title, dislikedKeywords: normalizedKeywords)
        }
    }
}