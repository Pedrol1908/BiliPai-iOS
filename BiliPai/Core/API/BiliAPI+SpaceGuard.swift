import Foundation

extension BiliAPI {
    /// UP主空间大航海 / 舰队列表（上游 getMemberGuard / xlive/app-ucenter/v1/guard/MainGuardCardAll）
    func spaceMemberGuard(ruid: Int, page: Int = 1, pageSize: Int = 30) async throws -> SpaceMemberGuardPage {
        let data: SpaceMemberGuardData = try await transport.requestAbsolute(
            "https://api.live.bilibili.com/xlive/app-ucenter/v1/guard/MainGuardCardAll",
            params: [("ruid", "\(ruid)"), ("page", "\(page)"), ("page_size", "\(pageSize)")]
        )
        return SpaceMemberGuardPage(list: data.guardTopList ?? [], hasMore: (data.hasMore?.value ?? 0) == 1)
    }
}
