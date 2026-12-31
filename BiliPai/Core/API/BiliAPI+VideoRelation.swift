import Foundation

/// 视频互动关系（上游 getVideoRelation / GET x/web-interface/archive/relation）
struct VideoRelationData: Codable {
    let like: FlexibleBool?
    let coin: FlexibleBool?
    let favorite: FlexibleBool?
    let follow: FlexibleBool?
}

extension BiliAPI {
    func videoRelation(bvid: String, aid: Int) async throws -> VideoRelationData {
        var params: [(String, String)] = []
        if aid > 0 { params.append(("aid", "\(aid)")) } else if !bvid.isEmpty { params.append(("bvid", bvid)) }
        return try await transport.request("/x/web-interface/archive/relation", params: params, acceptsNotLoggedIn: true)
    }
}
