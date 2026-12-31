import Foundation

struct SpacePrivacyPayload: Codable {
    let favVideo: FlexibleInt?
    let bangumi: FlexibleInt?
    let comic: FlexibleInt?
    let coinsVideo: FlexibleInt?
    let likesVideo: FlexibleInt?
    let playedGame: FlexibleInt?
    let dressUp: FlexibleInt?
    let disableFollowing: FlexibleInt?
    let disableShowFans: FlexibleInt?
    let closeSpaceMedal: FlexibleInt?
    let onlyShowWearing: FlexibleInt?
    let disableShowSchool: FlexibleInt?
    let livePlayback: FlexibleInt?
    let chargeVideo: FlexibleInt?
    let lessonVideo: FlexibleInt?
}

struct SpacePrivacyResponseData: Codable {
    let privacy: SpacePrivacyPayload?
}

extension BiliAPI {
    /// 空间公开范围（上游 getSpacePrivacy / GET x/space/setting/app）
    func spacePrivacy(mid: Int) async throws -> SpacePrivacyPayload? {
        let data: SpacePrivacyResponseData = try await transport.request("/x/space/setting/app", params: [("mid", "\(mid)")])
        return data.privacy
    }

    /// 批量修改空间公开范围（上游 updateSpacePrivacy / POST x/space/privacy/batch/modify）
    @discardableResult
    func updateSpacePrivacy(_ fields: [String: Int]) async throws -> EmptyPayload {
        var params = fields.map { ($0.key, "\($0.value)") }
        params.append(("csrf", vault.cookies["bili_jct"] ?? ""))
        return try await transport.postForm("/x/space/privacy/batch/modify", params: params)
    }
}
