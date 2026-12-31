import Foundation

enum VideoNoteError: LocalizedError {
    case notLoggedIn
    case missingCSRF
    case missingNoteId

    var errorDescription: String? {
        switch self {
        case .notLoggedIn: return "请先登录后再使用视频笔记"
        case .missingCSRF: return "登录态缺少 CSRF，请重新登录后再试"
        case .missingNoteId: return "保存成功但缺少笔记 ID"
        }
    }
}

extension BiliAPI {
    /// 视频公开笔记列表（上游 getPublicVideoNoteList）
    func videoNotes(aid: Int, page: Int = 1) async throws -> VideoNoteListPayload {
        try await transport.request("/x/note/publish/list/archive", params: [
            ("oid", "\(aid)"), ("oid_type", "0"), ("ps", "10"), ("pn", "\(page)")
        ])
    }

    /// 私有笔记 ID 列表（上游 getPrivateVideoNoteIds / x/note/list/archive）
    func privateVideoNoteIds(aid: Int) async throws -> [String] {
        var params: [(String, String)] = [("oid", "\(aid)"), ("oid_type", "0")]
        if let csrf = vault.cookies["bili_jct"], !csrf.isEmpty { params.append(("csrf", csrf)) }
        let response: VideoNoteArchiveListResponse = try await transport.request("/x/note/list/archive", params: params)
        return response.data?.ids ?? []
    }

    /// 私有笔记详情（上游 getPrivateVideoNoteInfo / x/note/info）
    func privateVideoNoteInfo(aid: Int, noteId: String) async throws -> VideoNoteInfoData? {
        let response: VideoNoteInfoResponse = try await transport.request("/x/note/info", params: [
            ("oid", "\(aid)"), ("oid_type", "0"), ("note_id", noteId)
        ])
        return response.data
    }

    /// 视频笔记入口是否被禁止（上游 getVideoNoteForbidState / x/note/is_forbid）
    func videoNoteForbid(aid: Int) async throws -> Bool {
        let response: VideoNoteForbidResponse = try await transport.request("/x/note/is_forbid", params: [("aid", "\(aid)")])
        return response.data?.forbidNoteEntrance ?? false
    }

    /// 保存/更新私有视频笔记（上游 savePrivateNote：字段 oid/oid_type/title/summary/content/tags/cls/from/cont_len/platform/publish/csrf）
    @discardableResult
    func savePrivateVideoNote(aid: Int, noteId: String?, title: String, document: VideoNoteDocument, publish: Bool = false) async throws -> String {
        guard vault.isLoggedIn else { throw VideoNoteError.notLoggedIn }
        let csrf = vault.cookies["bili_jct"] ?? ""
        guard !csrf.isEmpty else { throw VideoNoteError.missingCSRF }
        let encoded = VideoNoteContentCodec.encode(document)
        var params: [(String, String)] = [
            ("oid", "\(aid)"), ("oid_type", "0"), ("title", title),
            ("summary", encoded.summary), ("content", encoded.content), ("tags", encoded.tags),
            ("cls", "1"), ("from", "save"), ("cont_len", "\(encoded.contentLength)"),
            ("platform", "web"), ("publish", publish ? "1" : "0"), ("csrf", csrf)
        ]
        if let noteId, !noteId.isEmpty { params.append(("note_id", noteId)) }
        let data: VideoNoteSaveData = try await transport.postFormDecoding("/x/note/add", params: params)
        if let id = data.noteId?.value, id > 0 { return "\(id)" }
        if let noteId, !noteId.isEmpty { return noteId }
        throw VideoNoteError.missingNoteId
    }

    /// 删除私有视频笔记（上游 deleteVideoNote / x/note/del）
    func deletePrivateVideoNote(aid: Int, noteId: String) async throws {
        guard vault.isLoggedIn else { throw VideoNoteError.notLoggedIn }
        let csrf = vault.cookies["bili_jct"] ?? ""
        guard !csrf.isEmpty else { throw VideoNoteError.missingCSRF }
        try await transport.postForm("/x/note/del", params: [
            ("oid", "\(aid)"), ("note_id", noteId), ("csrf", csrf)
        ])
    }
}

