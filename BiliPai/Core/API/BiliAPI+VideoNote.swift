import Foundation

extension BiliAPI {
    /// 视频公开笔记列表（上游 getPublicVideoNoteList）
    func videoNotes(aid: Int, page: Int = 1) async throws -> VideoNoteListPayload {
        try await transport.request("/x/note/publish/list/archive", params: [
            ("oid", "\(aid)"), ("oid_type", "0"), ("ps", "10"), ("pn", "\(page)")
        ])
    }
}
