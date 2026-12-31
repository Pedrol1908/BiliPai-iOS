import Foundation

extension BiliAPI {
    /// 我的追番/追剧（上游 getMyFollowBangumi / x/space/bangumi/follow/list）
    func myFollowBangumi(vmid: Int, type: Int = 1, page: Int = 1, pageSize: Int = 30) async throws -> MyFollowBangumiData {
        try await transport.request("/x/space/bangumi/follow/list", params: [
            ("vmid", "\(vmid)"), ("type", "\(type)"), ("pn", "\(page)"), ("ps", "\(pageSize)")
        ])
    }
}
