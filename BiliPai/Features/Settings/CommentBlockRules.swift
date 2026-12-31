import Foundation
import Combine

/// 评论本地屏蔽规则类型（适配上游 CommentBlockRuleType）
enum CommentBlockRuleType: String, CaseIterable, Identifiable {
    case author
    case nickname
    case exactNickname
    case keyword

    var id: String { rawValue }

    var title: String {
        switch self {
        case .author: return "屏蔽作者 UID"
        case .nickname: return "屏蔽昵称关键词"
        case .exactNickname: return "屏蔽精确昵称"
        case .keyword: return "屏蔽评论关键词"
        }
    }

    var placeholder: String {
        switch self {
        case .author: return "输入作者 UID（纯数字）"
        case .nickname: return "昵称包含该词的评论将被隐藏"
        case .exactNickname: return "昵称完全匹配时隐藏"
        case .keyword: return "评论内容包含该词时隐藏"
        }
    }
}

/// 评论本地屏蔽规则（适配上游 CommentBlockRules / ContentFilterRules.commentBlockRules）
final class CommentBlockStore: ObservableObject {
    static let shared = CommentBlockStore()

    @Published var enabled: Bool { didSet { save() } }
    @Published var blockGoodsReply: Bool { didSet { save() } }
    @Published var blockRepeatedReplies: Bool { didSet { save() } }
    @Published var blockAiReplies: Bool { didSet { save() } }
    @Published var mentionMode: Int { didSet { save() } }
    @Published var pureEmotionOnly: Bool { didSet { save() } }
    @Published var maxBlockedLevel: Int { didSet { save() } }
    @Published var authors: [String] { didSet { save() } }
    @Published var nicknames: [String] { didSet { save() } }
    @Published var exactNicknames: [String] { didSet { save() } }
    @Published var keywords: [String] { didSet { save() } }

    private let defaults = UserDefaults.standard
    private let prefix = "bilipai.commentBlock."

    private init() {
        enabled = defaults.object(forKey: prefix + "enabled") as? Bool ?? true
        blockGoodsReply = defaults.object(forKey: prefix + "blockGoodsReply") as? Bool ?? false
        blockRepeatedReplies = defaults.object(forKey: prefix + "blockRepeatedReplies") as? Bool ?? false
        blockAiReplies = defaults.object(forKey: prefix + "blockAiReplies") as? Bool ?? false
        mentionMode = defaults.object(forKey: prefix + "mentionMode") as? Int ?? 0
        pureEmotionOnly = defaults.object(forKey: prefix + "pureEmotion") as? Bool ?? false
        maxBlockedLevel = defaults.object(forKey: prefix + "maxLevel") as? Int ?? -1
        authors = defaults.stringArray(forKey: prefix + "authors") ?? []
        nicknames = defaults.stringArray(forKey: prefix + "nicknames") ?? []
        exactNicknames = defaults.stringArray(forKey: prefix + "exactNicknames") ?? []
        keywords = defaults.stringArray(forKey: prefix + "keywords") ?? []
        _ = NotificationCenter.default.addObserver(forName: .settingsBackupRestored, object: nil, queue: .main) { [weak self] _ in
            self?.reload()
        }
    }

    /// 从 UserDefaults 重新载入评论屏蔽规则（设置备份恢复后刷新）
    func reload() {
        enabled = defaults.object(forKey: prefix + "enabled") as? Bool ?? true
        blockGoodsReply = defaults.object(forKey: prefix + "blockGoodsReply") as? Bool ?? false
        blockRepeatedReplies = defaults.object(forKey: prefix + "blockRepeatedReplies") as? Bool ?? false
        blockAiReplies = defaults.object(forKey: prefix + "blockAiReplies") as? Bool ?? false
        mentionMode = defaults.object(forKey: prefix + "mentionMode") as? Int ?? 0
        pureEmotionOnly = defaults.object(forKey: prefix + "pureEmotion") as? Bool ?? false
        maxBlockedLevel = defaults.object(forKey: prefix + "maxLevel") as? Int ?? -1
        authors = defaults.stringArray(forKey: prefix + "authors") ?? []
        nicknames = defaults.stringArray(forKey: prefix + "nicknames") ?? []
        exactNicknames = defaults.stringArray(forKey: prefix + "exactNicknames") ?? []
        keywords = defaults.stringArray(forKey: prefix + "keywords") ?? []
    }

    private func save() {
        defaults.set(enabled, forKey: prefix + "enabled")
        defaults.set(blockGoodsReply, forKey: prefix + "blockGoodsReply")
        defaults.set(blockRepeatedReplies, forKey: prefix + "blockRepeatedReplies")
        defaults.set(blockAiReplies, forKey: prefix + "blockAiReplies")
        defaults.set(mentionMode, forKey: prefix + "mentionMode")
        defaults.set(pureEmotionOnly, forKey: prefix + "pureEmotion")
        defaults.set(maxBlockedLevel, forKey: prefix + "maxLevel")
        defaults.set(authors, forKey: prefix + "authors")
        defaults.set(nicknames, forKey: prefix + "nicknames")
        defaults.set(exactNicknames, forKey: prefix + "exactNicknames")
        defaults.set(keywords, forKey: prefix + "keywords")
    }

    var isActive: Bool {
        guard enabled else { return false }
        return !authors.isEmpty || !nicknames.isEmpty || !exactNicknames.isEmpty || !keywords.isEmpty
            || mentionMode != 0 || pureEmotionOnly || blockRepeatedReplies || blockAiReplies || (maxBlockedLevel >= 0 && maxBlockedLevel <= 6)
    }

    func entries(for type: CommentBlockRuleType) -> [String] {
        switch type {
        case .author: return authors
        case .nickname: return nicknames
        case .exactNickname: return exactNicknames
        case .keyword: return keywords
        }
    }

    @discardableResult
    func add(_ raw: String, type: CommentBlockRuleType) -> Bool {
        guard let key = Self.normalizeKey(raw, type: type) else { return false }
        var list = entries(for: type)
        guard !list.contains(key) else { return true }
        list.append(key)
        setEntries(list, type: type)
        return true
    }

    func remove(_ value: String, type: CommentBlockRuleType) {
        setEntries(entries(for: type).filter { $0 != value }, type: type)
    }

    private func setEntries(_ list: [String], type: CommentBlockRuleType) {
        switch type {
        case .author: authors = list
        case .nickname: nicknames = list
        case .exactNickname: exactNicknames = list
        case .keyword: keywords = list
        }
    }

    static func normalizeKey(_ raw: String, type: CommentBlockRuleType) -> String? {
        let trimmed = raw.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmed.isEmpty else { return nil }
        switch type {
        case .author:
            let token = trimmed.split(whereSeparator: { $0.isWhitespace }).first.map(String.init) ?? trimmed
            guard let mid = Int(token), mid > 0 else { return nil }
            return String(mid)
        case .nickname, .exactNickname:
            return normalizeNickname(trimmed)
        case .keyword:
            return trimmed.lowercased()
        }
    }

    private static func normalizeNickname(_ value: String) -> String? {
        let cleaned = value.filter { !"\u{200B}\u{200E}\u{200F}\u{2060}\u{FEFF}".contains($0) }
            .trimmingCharacters(in: .whitespacesAndNewlines)
        return cleaned.isEmpty ? nil : cleaned.lowercased()
    }

    private static func nicknameVariants(_ raw: String) -> [String] {
        guard let name = normalizeNickname(raw) else { return [] }
        var set = Set<String>([name])
        if name.hasPrefix("@") || name.hasPrefix("＠") {
            let rest = name.dropFirst().trimmingCharacters(in: .whitespaces)
            if !rest.isEmpty {
                set.insert(rest)
                set.insert("@\(rest)")
                set.insert("＠\(rest)")
            }
        } else {
            set.insert("@\(name)")
            set.insert("＠\(name)")
        }
        return Array(set)
    }

    /// 带货评论判定（对齐上游 GoodsReplyFilter.isGoodsReply：含高能带货链接，或 URL 标记 is_goods / extra 含带货字段）
    static func isGoodsReply(_ comment: CommentReply) -> Bool {
        guard let content = comment.content else { return false }
        if let message = content.message, message.contains("https://gaoneng.bilibili.com/tetris") { return true }
        for url in (content.urls ?? [:]).values {
            if url.isGoods?.value == true { return true }
            if let extra = url.extra, extra["goods_cm_control"]?.string == "1" || extra["goods_item_id"] != nil || extra["goods_prefetched_cache"] != nil {
                return true
            }
        }
        return false
    }

    func blocks(_ comment: CommentReply) -> Bool {
        if blockGoodsReply && Self.isGoodsReply(comment) { return true }
        return blocks(
            mid: comment.mid?.value,
            nickname: comment.member?.uname ?? "",
            body: comment.content?.message ?? "",
            authorLevel: comment.member?.level?.value
        )
    }

    func blocks(mid: Int?, nickname: String, body: String, authorLevel: Int? = nil) -> Bool {
        guard isActive else { return false }
        if let mid, authors.contains(String(mid)) { return true }
        if maxBlockedLevel >= 0, maxBlockedLevel <= 6, let level = authorLevel, level >= 0, level <= maxBlockedLevel {
            return true
        }
        if !nicknames.isEmpty || !exactNicknames.isEmpty, let name = Self.normalizeNickname(nickname) {
            let exact = exactNicknames.flatMap(Self.nicknameVariants)
            if exact.contains(name) { return true }
            let fuzzy = nicknames.flatMap(Self.nicknameVariants)
            if fuzzy.contains(where: { name.contains($0) }) { return true }
        }
        let cleanBody = Self.bodyWithoutReplyPrefix(body)
        switch mentionMode {
        case 1: if Self.isPureMention(cleanBody) { return true }
        case 2: if Self.isPureMention(cleanBody) || Self.mentionCount(cleanBody) >= 2 { return true }
        case 3: if Self.mentionCount(cleanBody) >= 1 { return true }
        default: break
        }
        if pureEmotionOnly && Self.isPureEmotion(cleanBody) { return true }
        for keyword in keywords where !keyword.isEmpty {
            if body.range(of: keyword, options: .caseInsensitive) != nil { return true }
        }
        return false
    }

    private static let replyPrefixRegex = try? NSRegularExpression(pattern: "^\\s*回复\\s*[@＠][^@＠:：\\r\\n]+[:：]")
    private static let mentionRegex = try? NSRegularExpression(pattern: "[@＠][^@＠\\s\\[\\],，。．、:：!?！？;；]+")

    private static func bodyWithoutReplyPrefix(_ body: String) -> String {
        guard let regex = replyPrefixRegex else { return body }
        let ns = body as NSString
        if let match = regex.firstMatch(in: body, range: NSRange(location: 0, length: ns.length)) {
            return ns.substring(from: match.range.location + match.range.length)
        }
        return body
    }

    private static func mentionCount(_ body: String) -> Int {
        guard let regex = mentionRegex else { return 0 }
        return regex.numberOfMatches(in: body, range: NSRange(location: 0, length: (body as NSString).length))
    }

    private static func isPureMention(_ body: String) -> Bool {
        guard let regex = mentionRegex, mentionCount(body) > 0 else { return false }
        let stripped = regex.stringByReplacingMatches(in: body, options: [], range: NSRange(location: 0, length: (body as NSString).length), withTemplate: "")
        let leftover = stripped.trimmingCharacters(in: CharacterSet.whitespacesAndNewlines.union(.punctuationCharacters).union(.symbols))
        return leftover.isEmpty
    }

    private static func isPureEmotion(_ body: String) -> Bool {
        let trimmed = body.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmed.isEmpty else { return false }
        let allowed = CharacterSet.whitespacesAndNewlines.union(.punctuationCharacters).union(.symbols)
        return trimmed.unicodeScalars.allSatisfy { allowed.contains($0) }
    }
}