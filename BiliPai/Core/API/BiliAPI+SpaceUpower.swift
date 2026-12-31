import Foundation

extension BiliAPI {
    /// 空间充电排行（上游 getUpowerRank / x/upower/up/member/rank/v2）
    func spaceUpowerRank(upMid: Int, privilegeType: Int? = nil) async throws -> SpaceUpowerRankData {
        var params: [(String, String)] = [
            ("up_mid", "\(upMid)"), ("pn", "1"), ("ps", "100"),
            ("mobi_app", "web"), ("web_location", "333.1196")
        ]
        if let privilegeType { params.append(("privilege_type", "\(privilegeType)")) }
        return try await transport.request("/x/upower/up/member/rank/v2", params: params)
    }
}
