import Foundation

/// 上游 video/usecase/VideoEngagementRelationship.kt 的 Swift 对照：互动关系查询失败不再伪装成未投币/未收藏/未关注。
struct VideoEngagementRelation: Equatable {
    var isLiked: Bool = false
    var isDisliked: Bool = false
    var isFavorited: Bool = false
    var isFollowing: Bool = false
    var coinCount: Int = 0
}

enum VideoEngagementRelationshipPolicy {
    /// 失败原样返回 Result.failure，不转换为空关系。
    static func query(aid: Int64, bvid: String, loader: (Int64, String) async -> Result<VideoEngagementRelation, Error>) async -> Result<VideoEngagementRelation, Error> {
        if aid <= 0 && bvid.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty {
            return .failure(NSError(domain: "bilipai.engagement", code: -1, userInfo: [NSLocalizedDescriptionKey: "缺少视频标识"]))
        }
        return await loader(aid, bvid)
    }
}