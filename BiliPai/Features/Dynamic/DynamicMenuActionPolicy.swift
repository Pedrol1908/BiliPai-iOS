import Foundation

/// 上游 dynamic/components/DynamicMenuActionPolicy.kt 的 Swift 对照：动态更多菜单能力、举报原因、管理动作分发与编辑草稿恢复。
enum DynamicManageAction: Equatable {
    case notInterested(dynamicId: String)
    case toggleTop(dynamicId: String, isCurrentlyTop: Bool)
    case setVisibility(dynamicId: String, dynType: Int, isPrivate: Bool)
    case setReplySubject(oid: Int64, replyType: Int, action: Int)
    case blockAuthor(authorMid: Int64, authorName: String, authorFace: String)
    case report(dynamicId: String, authorMid: Int64)
    case edit(dynamicId: String, initialDraft: DynamicPublishDraft, replyOid: Int64? = nil, replyType: Int = 0)
}

func dispatchDynamicManageAction(_ action: DynamicManageAction, onReport: (DynamicManageAction) -> Void, onEdit: (DynamicManageAction) -> Void, onNotInterested: (DynamicManageAction) -> Void, onOther: (DynamicManageAction) -> Void) {
    switch action {
    case .report: onReport(action)
    case .edit: onEdit(action)
    case .notInterested: onNotInterested(action)
    default: onOther(action)
    }
}

struct DynamicMenuCapabilities: Equatable {
    let isOwnDynamic: Bool
    let canToggleTop: Bool
    let canSetVisibility: Bool
    let canManageComments: Bool
    let canEdit: Bool
    let canBlockAuthor: Bool
    let canReport: Bool
    let isPrivate: Bool
}

struct DynamicMenuItemInput: Equatable {
    var type: String = ""
    var privateStatus: Int = 0
}

func resolveDynamicMenuCapabilities(menuItems: [DynamicMenuItemInput], authorMid: Int64, currentUserMid: Int64?) -> DynamicMenuCapabilities {
    let types = Set(menuItems.map { $0.type })
    let hasAuthorOnlyServerAction = types.contains("THREE_POINT_EDIT") || types.contains("THREE_POINT_PRIVATE") || types.contains("THREE_POINT_DELETE") || types.contains("THREE_POINT_TOP")
    let isOwnDynamic = ((currentUserMid ?? 0) > 0 && authorMid == currentUserMid) || hasAuthorOnlyServerAction
    let privateStatus = menuItems.first { $0.type == "THREE_POINT_PRIVATE" }?.privateStatus ?? 0
    return DynamicMenuCapabilities(
        isOwnDynamic: isOwnDynamic,
        canToggleTop: isOwnDynamic,
        canSetVisibility: isOwnDynamic && types.contains("THREE_POINT_PRIVATE"),
        canManageComments: isOwnDynamic,
        canEdit: isOwnDynamic && types.contains("THREE_POINT_EDIT"),
        canBlockAuthor: !isOwnDynamic && authorMid > 0,
        canReport: !isOwnDynamic && (types.isEmpty || types.contains("THREE_POINT_REPORT")),
        isPrivate: privateStatus == 1
    )
}

struct DynamicReportReason: Equatable {
    let type: Int
    let label: String
}

func resolveDynamicReportReasons() -> [DynamicReportReason] {
    [
        DynamicReportReason(type: 4, label: "垃圾广告"),
        DynamicReportReason(type: 8, label: "引战"),
        DynamicReportReason(type: 1, label: "色情"),
        DynamicReportReason(type: 5, label: "人身攻击"),
        DynamicReportReason(type: 3, label: "违法信息"),
        DynamicReportReason(type: 9, label: "涉政谣言"),
        DynamicReportReason(type: 10, label: "涉社会事件谣言"),
        DynamicReportReason(type: 12, label: "虚假不实信息"),
        DynamicReportReason(type: 13, label: "违法信息外链"),
        DynamicReportReason(type: 0, label: "其他")
    ]
}

struct DynamicPublishPic: Equatable {
    var imgSrc: String
    var imgWidth: Int = 0
    var imgHeight: Int = 0
    var imgSize: Float = 0
}

struct DynamicPublishMention: Equatable {
    var uid: Int64
    var name: String
}

struct DynamicPublishTopic: Equatable {
    var id: Int64
    var name: String
}

struct DynamicPublishToken: Equatable {
    var start: Int
    var end: Int
    var type: Int
    var rid: String
    var text: String
}

struct DynamicRichTextIssue: Equatable {
    var start: Int
    var end: Int
}

struct DynamicUnlocatedRichText: Equatable {
    var label: String
}

struct DynamicPublishDraft: Equatable {
    var text: String = ""
    var title: String = ""
    var imageUris: [String] = []
    var voteId: Int64 = 0
    var voteTitle: String = ""
    var reserveId: Int64 = 0
    var isPrivate: Bool = false
    var mentions: [DynamicPublishMention] = []
    var emotes: [String] = []
    var topic: DynamicPublishTopic? = nil
    var existingImages: [DynamicPublishPic] = []
    var richTokens: [DynamicPublishToken] = []
    var hasUnresolvedRichText: Bool = false
    var unresolvedRichTextRanges: [DynamicRichTextIssue] = []
    var hasUnlocatedRichText: Bool = false
    var unlocatedRichTextItems: [DynamicUnlocatedRichText] = []
}

struct DynamicRestoredRichText: Equatable {
    var tokens: [DynamicPublishToken]
    var unresolved: Bool
    var issues: [DynamicRichTextIssue] = []
    var unlocated: Bool = false
    var unlocatedItems: [DynamicUnlocatedRichText] = []
}

struct DynamicEditRichNode: Equatable {
    var type: String = ""
    var text: String = ""
    var origText: String = ""
    var rid: String? = nil
    var emojiText: String = ""
    var emojiUrl: String = ""
}

struct DynamicEditAdditionalInput: Equatable {
    var voteId: Int64 = 0
    var voteDesc: String = ""
    var reserveId: Int64 = 0
}

struct DynamicEditItemInput: Equatable {
    var dynamicId: String = ""
    var descText: String = ""
    var opusTitle: String = ""
    var opusSummaryText: String = ""
    var richNodes: [DynamicEditRichNode] = []
    var drawImages: [DynamicPublishPic] = []
    var opusPics: [DynamicPublishPic] = []
    var additional: DynamicEditAdditionalInput? = nil
    var privateStatus: Int = 0
    var topicId: Int64 = 0
    var topicName: String = ""
}

private let dynamicMentionRegex = try! NSRegularExpression(pattern: "(?<![\\w@])@[^\\s@，。！？、：；,.!?;:]{1,30}")
private let dynamicEmoteRegex = try! NSRegularExpression(pattern: "\\[[^\\[\\]\\r\\n]{1,30}]")

private func dynamicRegexIssues(_ text: String, regex: NSRegularExpression) -> [DynamicRichTextIssue] {
    let ns = text as NSString
    return regex.matches(in: text, options: [], range: NSRange(location: 0, length: ns.length)).map { DynamicRichTextIssue(start: $0.range.location, end: $0.range.location + $0.range.length) }
}

/// Map server nodes to the displayed text without guessing between repeated matches.
func restoreDynamicEditTokens(text: String, nodes: [DynamicEditRichNode]) -> DynamicRestoredRichText {
    if nodes.isEmpty {
        var issues = dynamicRegexIssues(text, regex: dynamicMentionRegex) + dynamicRegexIssues(text, regex: dynamicEmoteRegex)
        var seen = Set<String>()
        issues = issues.filter { seen.insert("\($0.start)-\($0.end)").inserted }.sorted { $0.start < $1.start }
        return DynamicRestoredRichText(tokens: [], unresolved: !issues.isEmpty, issues: issues)
    }
    func variants(_ node: DynamicEditRichNode) -> [String] {
        var values: [String] = []
        for raw in [node.text, node.origText, node.emojiText] where !raw.isEmpty && !values.contains(raw) { values.append(raw) }
        return values.sorted { $0.count > $1.count }
    }
    func isSpecial(_ node: DynamicEditRichNode) -> Bool { node.type.uppercased().contains("AT") || node.type.uppercased().contains("EMOJI") }
    func tokenFor(_ node: DynamicEditRichNode, start: Int, matched: String) -> DynamicPublishToken? {
        let type: Int
        if node.type.uppercased().contains("AT") && (Int64(node.rid ?? "") ?? 0) > 0 { type = 2 }
        else if node.type.uppercased().contains("EMOJI") { type = 9 }
        else { return nil }
        let tokenText = type == 2 ? matched.trimmingCharacters(in: .whitespacesAndNewlines) : matched
        if tokenText.isEmpty { return nil }
        return DynamicPublishToken(start: start, end: start + tokenText.count, type: type, rid: type == 2 ? (node.rid ?? "") : "", text: tokenText)
    }
    var offset = 0
    var exact: [DynamicPublishToken] = []
    var complete = true
    for node in nodes {
        guard let match = variants(node).first(where: { text.dropFirst(offset).hasPrefix($0) }) else { complete = false; break }
        if isSpecial(node) {
            guard let token = tokenFor(node, start: offset, matched: match) else { complete = false; break }
            exact.append(token)
        }
        offset += match.count
    }
    if complete && offset == text.count { return DynamicRestoredRichText(tokens: exact, unresolved: false) }

    var cursor = 0
    var unresolved = false
    var unlocatedItems: [DynamicUnlocatedRichText] = []
    var issues: [DynamicRichTextIssue] = []
    var result: [DynamicPublishToken] = []
    let nsText = text as NSString
    for node in nodes {
        var matches: [(Int, String)] = []
        for variant in variants(node) {
            var searchRange = NSRange(location: cursor, length: max(nsText.length - cursor, 0))
            while searchRange.length > 0 {
                let found = nsText.range(of: variant, options: [], range: searchRange)
                if found.location == NSNotFound { break }
                matches.append((found.location, variant))
                let next = found.location + 1
                searchRange = NSRange(location: next, length: max(nsText.length - next, 0))
            }
        }
        var seenMatch = Set<String>()
        matches = matches.filter { seenMatch.insert("\($0.0)|\($0.1)").inserted }
        let positions = Set(matches.map { $0.0 })
        if positions.count != 1 {
            if isSpecial(node) {
                unresolved = true
                if matches.isEmpty {
                    let hint = variants(node).first.map { String($0.prefix(60)) }
                    let kind = node.type.uppercased().contains("EMOJI") ? "表情" : "@ 用户"
                    unlocatedItems.append(DynamicUnlocatedRichText(label: hint.map { "\(kind)：\($0)" } ?? "未定位的\(kind)"))
                } else {
                    for (start, group) in Dictionary(grouping: matches, by: { $0.0 }) {
                        let maxLen = group.map { $0.1.count }.max() ?? 0
                        issues.append(DynamicRichTextIssue(start: start, end: start + maxLen))
                    }
                }
            }
            continue
        }
        let start = positions.first!
        let match = matches.filter { $0.0 == start }.max { $0.1.count < $1.1.count }!.1
        cursor = start + match.count
        if isSpecial(node) {
            if let token = tokenFor(node, start: start, matched: match) { result.append(token) }
            else { unresolved = true; issues.append(DynamicRichTextIssue(start: start, end: start + match.count)) }
        }
    }
    var dedupIssues: [DynamicRichTextIssue] = []
    var issueSeen = Set<String>()
    for issue in issues where issueSeen.insert("\(issue.start)-\(issue.end)").inserted { dedupIssues.append(issue) }
    let unresolvedRanges = dedupIssues.filter { issue in !result.contains { $0.start <= issue.start && $0.end >= issue.end } }
    if unresolved && unresolvedRanges.isEmpty && unlocatedItems.isEmpty {
        unlocatedItems.append(DynamicUnlocatedRichText(label: "未定位的 @ 或表情"))
    }
    return DynamicRestoredRichText(tokens: result, unresolved: unresolved, issues: unresolvedRanges, unlocated: !unlocatedItems.isEmpty, unlocatedItems: unlocatedItems)
}

func resolveDynamicEditDraft(_ item: DynamicEditItemInput) -> DynamicPublishDraft {
    let richNodes = item.richNodes
    var images: [DynamicPublishPic] = []
    var seenSrc = Set<String>()
    for image in item.drawImages + item.opusPics where !image.imgSrc.isEmpty && seenSrc.insert(image.imgSrc).inserted { images.append(image) }
    let editText = item.descText.isEmpty ? item.opusSummaryText : item.descText
    let restored = restoreDynamicEditTokens(text: editText, nodes: richNodes)
    let mentions: [DynamicPublishMention] = {
        var seen = Set<Int64>()
        var values: [DynamicPublishMention] = []
        for node in richNodes where node.type.uppercased().contains("AT") {
            guard let uid = Int64(node.rid ?? ""), uid > 0, seen.insert(uid).inserted else { continue }
            let name = node.text.trimmingCharacters(in: .whitespacesAndNewlines).replacingOccurrences(of: "^", with: "")
            values.append(DynamicPublishMention(uid: uid, name: name))
        }
        return values
    }()
    var emotes: [String] = []
    for node in richNodes where node.type.uppercased().contains("EMOJI") {
        let value = !node.text.isEmpty ? node.text : (!node.origText.isEmpty ? node.origText : node.emojiText)
        if !value.isEmpty && !emotes.contains(value) { emotes.append(value) }
    }
    let topic: DynamicPublishTopic? = item.topicId > 0 ? DynamicPublishTopic(id: item.topicId, name: item.topicName) : nil
    return DynamicPublishDraft(text: editText, title: item.opusTitle, imageUris: images.map { $0.imgSrc }, voteId: item.additional?.voteId ?? 0, voteTitle: item.additional?.voteDesc ?? "", reserveId: item.additional?.reserveId ?? 0, isPrivate: item.privateStatus == 1, mentions: mentions, emotes: emotes, topic: topic, existingImages: images, richTokens: restored.tokens, hasUnresolvedRichText: restored.unresolved, unresolvedRichTextRanges: restored.issues, hasUnlocatedRichText: restored.unlocated, unlocatedRichTextItems: restored.unlocatedItems)
}

let DYNAMIC_REPLY_ACTION_ENABLE_SELECTION = 1
let DYNAMIC_REPLY_ACTION_DISABLE_SELECTION = 2
let DYNAMIC_REPLY_ACTION_CLOSE_REPLY = 3
let DYNAMIC_REPLY_ACTION_OPEN_REPLY = 4
func resolveDynamicPinnedMenuLabel(isCurrentlyTop: Bool) -> String { isCurrentlyTop ? "取消置顶" : "置顶" }