import Foundation

extension BiliAPI {
    /// 直播间表情包（上游 getLiveEmoticons / xlive/web-ucenter/v2/emoticon/GetEmoticons）
    func liveEmoticons(roomID: Int) async throws -> [EmoticonPkg] {
        let data: LiveEmoticonData = try await transport.requestAbsolute(
            "https://api.live.bilibili.com/xlive/web-ucenter/v2/emoticon/GetEmoticons",
            params: [("platform", "pc"), ("room_id", "\(roomID)")]
        )
        return data.data ?? []
    }
}
