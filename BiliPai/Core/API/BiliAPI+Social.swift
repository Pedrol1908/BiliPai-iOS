import Foundation

struct RelationStatus: Codable {
    let attribute: FlexibleInt?
}

struct RelationStatusPayload: Codable {
    let relation: RelationStatus?
}

extension BiliAPI {
    // MARK: - 视频互动
    func likeVideo(bvid: String, liked: Bool) async throws -> EmptyPayload {
        try await transport.postForm("/x/web-interface/like", params: [
            ("bvid", bvid), ("like", liked ? "1" : "2"), ("csrf", vault.cookies["bili_jct"] ?? "")
        ])
    }

    func coinVideo(bvid: String, multiply: Int = 2) async throws -> EmptyPayload {
        try await transport.postForm("/x/web-interface/coin/add", params: [
            ("bvid", bvid), ("multiply", "\(multiply)"), ("select_like", "1"),
            ("csrf", vault.cookies["bili_jct"] ?? "")
        ])
    }

    func favoriteVideo(bvid: String, aid: Int, folderID: Int) async throws -> EmptyPayload {
        try await transport.postForm("/x/v3/fav/resource/add", params: [
            ("rid", "\(aid)"), ("type", "2"), ("fid", "\(folderID)"),
            ("title", bvid), ("csrf", vault.cookies["bili_jct"] ?? "")
        ])
    }

    func sendDanmaku(cid: Int, aid: Int, text: String, color: UInt32 = 0xFFFFFF, mode: Int = 1) async throws -> EmptyPayload {
        let now = Date().timeIntervalSince1970
        return try await transport.postForm("/x/v2/dm/add", params: [
            ("type", "1"), ("oid", "\(cid)"), ("msg", text),
            ("color", "\(color)"), ("fontsize", "25"), ("mode", "\(mode)"),
            ("rnd", "\(Int(now * 1000))"), ("time", String(format: "%.3f", now)),
            ("csrf", vault.cookies["bili_jct"] ?? "")
        ])
    }

    // MARK: - 关注关系
    func followings(mid: Int, page: Int = 1) async throws -> [RelationUser] {
        let payload: RelationPayload = try await transport.request("/x/relation/followings", params: [
            ("vmid", "\(mid)"), ("pn", "\(page)"), ("ps", "20")
        ])
        return payload.list ?? []
    }

    func followers(mid: Int, page: Int = 1) async throws -> [RelationUser] {
        let payload: RelationPayload = try await transport.request("/x/relation/followers", params: [
            ("vmid", "\(mid)"), ("pn", "\(page)"), ("ps", "20")
        ])
        return payload.list ?? []
    }

    func modifyRelation(fid: Int, follow: Bool) async throws -> EmptyPayload {
        try await transport.postForm("/x/relation/modify", params: [
            ("fid", "\(fid)"), ("act", follow ? "1" : "2"), ("reSrc", "11"),
            ("csrf", vault.cookies["bili_jct"] ?? "")
        ])
    }

    func userStat(mid: Int) async throws -> UserStatPayload {
        try await transport.request("/x/relation/stat", params: [("vmid", "\(mid)")])
    }

    /// 查询是否已关注（上游 /x/relation：attribute 2/6 为已关注/互关）
    func relationFollowing(mid: Int) async throws -> Bool {
        let payload: RelationStatusPayload = try await transport.request("/x/relation", params: [("fid", "\(mid)")])
        let attr = payload.relation?.attribute?.value ?? 0
        return attr == 2 || attr == 6
    }
}