import Foundation

/// 上游 dynamic/components/DynamicShareToMessageDialog.kt 的 Swift 对照：动态分享到消息（卡片 JSON id/title/headline/source/thumb?/author/author_id、评论类型 17 视为动态 source=11 否则 source=2、正文取 desc 否则 opus 摘要截 120 字、标题空则用正文、缩略图动态取作者头像/其它取 opus 首图；群聊/私聊会话展示名与资料获取中文案；成功文案键 w11_shared_to_people_fmt）。
let DYNAMIC_SHARE_SOURCE_DYNAMIC = 11
let DYNAMIC_SHARE_SOURCE_OTHER = 2
let DYNAMIC_SHARE_BODY_MAX_CHARS = 120
let DYNAMIC_COMMENT_TYPE_OPUS = 17
let DYNAMIC_SHARE_SUCCESS_RESOURCE = "w11_shared_to_people_fmt"

struct DynamicShareCardInputSpec: Equatable {
    let idStr: String
    let ridStr: String
    let commentType: Int?
    let opusTitle: String
    let descText: String
    let opusSummary: String
    let authorFace: String
    let firstOpusPicUrl: String
    let authorName: String
    let authorMid: Int64
}

struct DynamicShareCardContentSpec: Equatable {
    let id: String
    let title: String
    let headline: String
    let source: Int
    let thumb: String?
    let author: String
    let authorId: String
}

func resolveDynamicShareCardContentSpec(_ input: DynamicShareCardInputSpec) -> DynamicShareCardContentSpec {
    let isDynamic = input.commentType == DYNAMIC_COMMENT_TYPE_OPUS
    var body = input.descText.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty ? input.opusSummary : input.descText
    if body.count > DYNAMIC_SHARE_BODY_MAX_CHARS { body = String(body.prefix(DYNAMIC_SHARE_BODY_MAX_CHARS)) }
    let trimmedTitle = input.opusTitle
    let title = trimmedTitle.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty ? body : trimmedTitle
    let sourceId: String
    if isDynamic {
        sourceId = input.idStr
    } else {
        sourceId = input.ridStr.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty ? input.idStr : input.ridStr
    }
    let rawThumb = isDynamic ? input.authorFace : input.firstOpusPicUrl
    let thumb = rawThumb.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty ? nil : rawThumb
    return DynamicShareCardContentSpec(id: sourceId, title: title, headline: "", source: isDynamic ? DYNAMIC_SHARE_SOURCE_DYNAMIC : DYNAMIC_SHARE_SOURCE_OTHER, thumb: thumb, author: input.authorName, authorId: input.authorMid != 0 ? String(input.authorMid) : "")
}

struct DynamicShareSessionInputSpec: Equatable {
    let sessionType: Int
    let groupName: String
    let groupCover: String
    let talkerId: Int64
    let accountName: String?
}

struct DynamicShareSessionPresentationSpec: Equatable {
    let name: String
    let avatarUrl: String
    let resolvingUserInfo: Bool
}

func resolveDynamicShareSessionPresentationSpec(session: DynamicShareSessionInputSpec, resolvingUserInfo: Bool, displayNameResolver: (String) -> String, displayAvatarResolver: () -> String) -> DynamicShareSessionPresentationSpec {
    if session.sessionType != 1 {
        let trimmed = session.groupName.trimmingCharacters(in: .whitespacesAndNewlines)
        let name = trimmed.isEmpty ? "群聊 \(session.talkerId)" : trimmed
        return DynamicShareSessionPresentationSpec(name: name, avatarUrl: session.groupCover, resolvingUserInfo: false)
    }
    if resolvingUserInfo {
        let trimmed = (session.accountName ?? "").trimmingCharacters(in: .whitespacesAndNewlines)
        let name = trimmed.isEmpty ? "正在获取用户资料…" : trimmed
        return DynamicShareSessionPresentationSpec(name: name, avatarUrl: displayAvatarResolver(), resolvingUserInfo: true)
    }
    return DynamicShareSessionPresentationSpec(name: displayNameResolver(""), avatarUrl: displayAvatarResolver(), resolvingUserInfo: false)
}