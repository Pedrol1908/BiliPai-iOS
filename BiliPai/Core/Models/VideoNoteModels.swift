import Foundation

// MARK: - 视频笔记（适配上游 getPublicVideoNoteList / PublicVideoNoteInfoResponse）
struct VideoNoteAuthor: Codable {
    let mid: FlexibleInt?
    let name: String?
    let face: String?
}

struct VideoNote: Codable, Identifiable {
    var id: Int { cvid?.value ?? 0 }
    let cvid: FlexibleInt?
    let title: String?
    let summary: String?
    let pubtime: String?
    let webUrl: String?
    let message: String?
    let author: VideoNoteAuthor?
}

struct VideoNoteListPayload: Codable {
    let list: [VideoNote]?
    let showPublicNote: Bool?
    let message: String?
}
