import Foundation

// MARK: - 空间音频（适配上游 SpaceAudioItem / SpaceAudioResponse）
struct SpaceAudioStatistic: Codable {
    let sid: FlexibleInt?
    let play: FlexibleInt?
    let collect: FlexibleInt?
    let comment: FlexibleInt?
    let share: FlexibleInt?
}

struct SpaceAudioItem: Codable, Identifiable {
    let songId: FlexibleInt?
    let uid: FlexibleInt?
    let uname: String?
    let author: String?
    let title: String?
    let cover: String?
    let intro: String?
    let duration: FlexibleInt?
    let passtime: FlexibleInt?
    let aid: FlexibleInt?
    let bvid: String?
    let playCount: FlexibleInt?
    let statistic: SpaceAudioStatistic?

    enum CodingKeys: String, CodingKey {
        case songId = "id"
        case uid, uname, author, title, cover, intro, duration, passtime, aid, bvid, playCount, statistic
    }

    var id: Int { songId?.value ?? 0 }
    var displayPlayCount: Int { statistic?.play?.value ?? playCount?.value ?? 0 }
}

struct SpaceAudioData: Codable {
    let curPage: FlexibleInt?
    let pageCount: FlexibleInt?
    let totalSize: FlexibleInt?
    let pageSize: FlexibleInt?
    let data: [SpaceAudioItem]?
}
