import Foundation

extension BiliAPI {
    /// UP主音频列表（上游 getSpaceAudioList / audio/music-service/web/song/upper）
    func spaceAudioList(uid: Int, page: Int = 1, pageSize: Int = 30, order: Int = 1) async throws -> [SpaceAudioItem] {
        let data: SpaceAudioData = try await transport.requestAbsolute(
            "https://api.bilibili.com/audio/music-service/web/song/upper",
            params: [
                ("uid", "\(uid)"), ("pn", "\(page)"), ("ps", "\(pageSize)"),
                ("order", "\(order)"), ("jsonp", "jsonp")
            ]
        )
        return data.data ?? []
    }
}
