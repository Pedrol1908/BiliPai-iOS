import Foundation

/// 上游 LiveDanmakuFilterPolicy.kt 的 Swift 对照：直播弹幕屏蔽规则匹配、纯表情弹幕判定与命中原因。
struct LiveShieldKeyword: Equatable { var keyword: String = "" }
struct LiveShieldUser: Equatable { var uid: Int64 = 0 }
struct LiveShieldInfo: Equatable {
    var keywords: [LiveShieldKeyword] = []
    var users: [LiveShieldUser] = []
    var level: Int = 0
    var rank: Int = 0
}

struct LiveFilterEmote: Equatable { var url: String = "" }

struct LiveShieldDanmakuItem: Equatable {
    var text: String = ""
    var uid: Int64 = 0
    var isSelf: Bool = false
    var isSystem: Bool = false
    var isSuperChat: Bool = false
    var isAdmin: Bool = false
    var guardLevel: Int = 0
    var userLevelKnown: Bool = false
    var userLevel: Int = 0
    var userRankKnown: Bool = false
    var userRank: Int = 0
    var inlineEmotes: [String: LiveFilterEmote] = [:]
    var emoticon: LiveFilterEmote? = nil
    var emoticonUrl: String? = nil
}

enum LiveDanmakuMatchedRule: Equatable {
    case keyword(String)
    case user(Int64)
    case level(Int)
    case rank
    case imageOnly
}

final class LiveDanmakuFilterPolicy {
    private let keywords: [String]
    private let userIds: Set<Int64>
    private let level: Int
    private let blockImageOnlyDanmaku: Bool
    private let blockNonFormalMembers: Bool

    init(info: LiveShieldInfo = LiveShieldInfo(), blockImageOnlyDanmaku: Bool = false) {
        self.keywords = info.keywords.map { $0.keyword }.filter { !$0.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty }
        self.userIds = Set(info.users.map { $0.uid }.filter { $0 > 0 })
        self.level = max(0, info.level)
        self.blockImageOnlyDanmaku = blockImageOnlyDanmaku
        self.blockNonFormalMembers = info.rank > 0
    }

    func matchedRule(_ item: LiveShieldDanmakuItem) -> LiveDanmakuMatchedRule? {
        if item.isSelf || item.isSystem || item.isSuperChat { return nil }
        if blockImageOnlyDanmaku && LiveDanmakuFilterPolicy.isImageOnlyLiveDanmaku(item) { return .imageOnly }
        if userIds.contains(item.uid) { return .user(item.uid) }
        if let keyword = keywords.first(where: { item.text.contains($0) }) { return .keyword(keyword) }
        let privileged = item.isAdmin || item.guardLevel > 0
        if !privileged && level > 0 && item.userLevelKnown && item.userLevel < level { return .level(level) }
        if !privileged && blockNonFormalMembers && item.userRankKnown && item.userRank < 10_000 { return .rank }
        return nil
    }

    func blocks(_ item: LiveShieldDanmakuItem) -> Bool {
        matchedRule(item) != nil
    }

    static func isImageOnlyLiveDanmaku(_ item: LiveShieldDanmakuItem) -> Bool {
        if item.isSystem || item.isSuperChat { return false }
        var resources = item.inlineEmotes
        if let emote = item.emoticon, !emote.url.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty {
            if resources[item.text] == nil { resources[item.text] = emote }
        }
        if resources.isEmpty { return false }
        if !item.text.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty {
            let segments = LiveDraftPreviewPolicy.splitLiveMessageEmotes(text: item.text, keys: Set(resources.keys))
            let nonEmoteText = segments.filter { !$0.1 }.map { $0.0.trimmingCharacters(in: .whitespacesAndNewlines) }.joined()
            if !nonEmoteText.isEmpty { return false }
        }
        return true
    }
}