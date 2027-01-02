import Foundation

/// 上游 share/ShareRichTextTools.kt 的 Swift 对照：发布与转发共用富文本工具（@ 提及与话题同时保留展示文字与资源身份、表情插入、启用门控与防抖）。
struct ShareMentionUserSpec: Equatable {
    var mid: Int64
    var name: String
}

struct ShareRichTextToolsSpec: Equatable {
    var enabled: Bool
    var retryDelayMs: Int64 = 300
    var canAppendMention: Bool
    var canAppendTopic: Bool
    var canAppendEmote: Bool
    var contentKey: String
    var preservesResourceIdentity: Bool = true
}

func resolveShareMentionText(_ user: ShareMentionUserSpec) -> String { "@\(user.name) " }

func resolveShareRichTextToolsSpec(contentKey: String, enabled: Bool, mentionQuery: String, topicQuery: String, emoteCatalogAvailable: Bool) -> ShareRichTextToolsSpec {
    let m = mentionQuery.trimmingCharacters(in: .whitespacesAndNewlines)
    let t = topicQuery.trimmingCharacters(in: .whitespacesAndNewlines)
    return ShareRichTextToolsSpec(enabled: enabled, canAppendMention: enabled && !m.isEmpty, canAppendTopic: enabled && !t.isEmpty, canAppendEmote: enabled && emoteCatalogAvailable, contentKey: contentKey)
}

func resolveShareTopicText(_ topicName: String) -> String { "#\(topicName)# " }