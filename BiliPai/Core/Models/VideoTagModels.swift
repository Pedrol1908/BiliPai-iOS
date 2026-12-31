import Foundation

// MARK: - 视频标签（适配上游 VideoTagResponse / VideoTag）
struct VideoTagCount: Codable {
    let view: FlexibleInt?
    let use: FlexibleInt?
    let atten: FlexibleInt?
}

struct VideoTag: Codable, Identifiable {
    var id: Int { tagId?.value ?? 0 }
    let tagId: FlexibleInt?
    let tagName: String?
    let musicId: String?
    let tagType: String?
    let jumpUrl: String?
    let cover: String?
    let content: String?
    let shortContent: String?
    let type: FlexibleInt?
    let state: FlexibleInt?
    let count: VideoTagCount?
}
