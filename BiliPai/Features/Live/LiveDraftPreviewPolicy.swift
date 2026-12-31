import Foundation

/// 上游 LiveDraftPreviewPolicy.kt 的 Swift 对照：直播草稿可预览文字表情资源与文本分段。
struct LiveDraftEmoticonItem: Equatable {
    var emoji: String = ""
    var url: String = ""
    var width: Int = 0
    var height: Int = 0
    var dmType: Int = 0
}

struct LiveDraftEmoticonPackage: Equatable {
    var items: [LiveDraftEmoticonItem] = []
}

struct LiveDraftMessageEmote: Equatable {
    let url: String
    let width: Int
    let height: Int
}

enum LiveDraftPreviewPolicy {
    static func liveDraftEmoteResources(packages: [LiveDraftEmoticonPackage]) -> [String: LiveDraftMessageEmote] {
        var resources: [String: LiveDraftMessageEmote] = [:]
        for pack in packages {
            for item in pack.items {
                if item.dmType == 0 && !item.emoji.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty && !item.url.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty {
                    resources[item.emoji] = LiveDraftMessageEmote(url: item.url, width: item.width, height: item.height)
                }
            }
        }
        return resources
    }

    static func splitLiveMessageEmotes(text: String, keys: Set<String>) -> [(String, Bool)] {
        if text.isEmpty || keys.isEmpty { return text.isEmpty ? [] : [(text, false)] }
        let sortedKeys = keys.filter { !$0.isEmpty }.sorted { $0.count > $1.count }
        if sortedKeys.isEmpty { return [(text, false)] }
        var segments: [(String, Bool)] = []
        var index = text.startIndex
        var buffer = ""
        while index < text.endIndex {
            let remainder = text[index...]
            if let key = sortedKeys.first(where: { remainder.hasPrefix($0) }) {
                if !buffer.isEmpty { segments.append((buffer, false)); buffer = "" }
                segments.append((key, true))
                index = text.index(index, offsetBy: key.count)
            } else {
                buffer.append(text[index])
                index = text.index(after: index)
            }
        }
        if !buffer.isEmpty { segments.append((buffer, false)) }
        return segments
    }

    static func liveDraftPreviewSegments(text: String, resources: [String: LiveDraftMessageEmote]) -> [(String, Bool)] {
        splitLiveMessageEmotes(text: text, keys: Set(resources.keys))
    }
}