import Foundation

extension BiliAPI {
    /// 视频标签（上游 getVideoTags / x/web-interface/view/detail/tag）
    func videoTags(bvid: String, cid: Int = 0) async throws -> [VideoTag] {
        var params: [(String, String)] = [("bvid", bvid)]
        if cid > 0 { params.append(("cid", "\(cid)")) }
        return try await transport.request("/x/web-interface/view/detail/tag", params: params)
    }
}
