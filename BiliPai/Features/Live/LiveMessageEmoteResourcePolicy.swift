import Foundation

/// 上游 LiveMessageEmoteResourcePolicy.kt 的 Swift 对照：直播间表情包转消息表情资源与解析器（聊天/画面弹幕共用）。
struct LiveEmoteResourceItem: Equatable {
    var url: String = ""
    var width: Int = 0
    var height: Int = 0
    var dmType: Int = 0
    var displayText: String = ""
    var emoticonUnique: String = ""
}

struct LiveEmoteResourcePackage: Equatable {
    var items: [LiveEmoteResourceItem] = []
}

struct LiveMessageEmoteResource: Equatable {
    let url: String
    var width: Int = 0
    var height: Int = 0
    var official: Bool = false
    var unique: String = ""
}

struct LiveDanmakuResourceMessage: Equatable {
    var text: String = ""
    var isSystem: Bool = false
    var isSuperChat: Bool = false
    var dmType: Int = 0
    var emoticon: LiveMessageEmoteResource? = nil
    var emoticonUrl: String? = nil
    var inlineEmotes: [String: LiveMessageEmoteResource] = [:]
}

enum LiveMessageEmoteResourcePolicy {
    static func messageEmote(_ item: LiveEmoteResourceItem) -> LiveMessageEmoteResource? {
        let url = item.url.trimmingCharacters(in: .whitespacesAndNewlines)
        if url.isEmpty { return nil }
        return LiveMessageEmoteResource(url: url, width: max(item.width, 1), height: max(item.height, 1), official: item.emoticonUnique.hasPrefix("official_"), unique: item.emoticonUnique)
    }
}

final class LiveMessageEmoteResolver {
    private let roomResources: [String: LiveMessageEmoteResource]
    private let standaloneResources: [String: LiveMessageEmoteResource]

    init(packages: [LiveEmoteResourcePackage]) {
        var room: [String: LiveMessageEmoteResource] = [:]
        var standalone: [String: LiveMessageEmoteResource] = [:]
        for pack in packages {
            for item in pack.items {
                if item.dmType == 0 && !item.displayText.isEmpty && !item.url.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty {
                    // roomResources key is emoji marker; displayText carries the marker text.
                    room[item.displayText] = LiveMessageEmoteResource(url: item.url, width: max(item.width, 1), height: max(item.height, 1), official: item.emoticonUnique.hasPrefix("official_"), unique: item.emoticonUnique)
                }
                if item.dmType == 1, let emote = LiveMessageEmoteResourcePolicy.messageEmote(item) {
                    if !item.displayText.isEmpty && standalone[item.displayText] == nil { standalone[item.displayText] = emote }
                    if !item.emoticonUnique.isEmpty && standalone[item.emoticonUnique] == nil { standalone[item.emoticonUnique] = emote }
                }
            }
        }
        self.roomResources = room
        self.standaloneResources = standalone
    }

    func resolve(_ message: LiveDanmakuResourceMessage) -> LiveDanmakuResourceMessage {
        if message.isSystem || message.isSuperChat { return message }
        var direct = message.emoticon.flatMap { $0.url.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty ? nil : $0 }
        if direct == nil, let url = message.emoticonUrl, !url.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty { direct = LiveMessageEmoteResource(url: url) }
        if direct == nil, message.dmType == 1 { direct = standaloneResources[message.text] }
        var inline = message.inlineEmotes
        let keys = roomResources.keys.sorted { $0.count > $1.count }
        var index = message.text.startIndex
        while index < message.text.endIndex {
            let remainder = message.text[index...]
            if let key = keys.first(where: { remainder.hasPrefix($0) }) {
                if let emote = roomResources[key] { inline[key] = emote }
                index = message.text.index(index, offsetBy: key.count)
            } else { index = message.text.index(after: index) }
        }
        for (key, emote) in message.inlineEmotes where !emote.url.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty { inline[key] = emote }
        var updated = message
        updated.emoticon = direct
        updated.emoticonUrl = direct?.url
        updated.inlineEmotes = inline
        return updated
    }
}