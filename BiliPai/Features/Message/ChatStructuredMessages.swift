import Foundation

/// 上游 ChatStructuredMessages.kt 的 Swift 对照：私信通知/推荐卡片/提示消息 JSON 解析。
struct ChatNoticeLink: Equatable {
    let label: String
    let url: String
}

struct ChatNoticeDetail: Equatable {
    let label: String
    let value: String
}

struct ChatNoticeContent: Equatable {
    let title: String
    let text: String
    let details: [ChatNoticeDetail]
    let links: [ChatNoticeLink]
}

struct ChatRecommendation: Equatable {
    let title: String
    let subtitle: String
    let cover: String
    let url: String
}

enum ChatStructuredMessages {
    private static func parseObject(_ content: String) -> [String: Any]? {
        guard let data = content.data(using: .utf8), let object = try? JSONSerialization.jsonObject(with: data) else { return nil }
        return object as? [String: Any]
    }

    private static func text(_ object: [String: Any], _ key: String) -> String {
        if let string = object[key] as? String { return string }
        if let number = object[key] as? NSNumber { return number.stringValue }
        return ""
    }

    static func parseChatNotice(_ content: String) -> ChatNoticeContent? {
        guard let root = parseObject(content) else { return nil }
        let modules = root["modules"] as? [[String: Any]] ?? []
        let details = modules.map { ChatNoticeDetail(label: text($0, "title"), value: text($0, "detail")) }
        var links: [ChatNoticeLink] = []
        for suffix in ["", "_2", "_3"] {
            let uri = text(root, "jump_uri" + suffix)
            if uri.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty { continue }
            let rawLabel = text(root, "jump_text" + suffix)
            let label = rawLabel.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty ? "查看详情" : rawLabel
            links.append(ChatNoticeLink(label: label, url: uri))
        }
        let body = text(root, "text")
        return ChatNoticeContent(title: text(root, "title"), text: body.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty ? text(root, "content") : body, details: details, links: links)
    }

    static func parseChatRecommendations(_ content: String) -> (String, [ChatRecommendation])? {
        guard let root = parseObject(content) else { return nil }
        let cards = (root["sub_cards"] as? [[String: Any]] ?? []).map { item in
            let subtitle = [text(item, "field2"), text(item, "field3")].filter { !$0.isEmpty }.joined(separator: "\n")
            return ChatRecommendation(title: text(item, "field1"), subtitle: subtitle, cover: text(item, "cover_url"), url: text(item, "jump_url"))
        }
        return (text(root, "main_title"), cards)
    }

    private static func extractTip(_ element: Any, depth: Int) -> String {
        if depth > 4 { return "" }
        if let array = element as? [Any] { return array.map { extractTip($0, depth: depth + 1) }.joined() }
        if let dict = element as? [String: Any] {
            if let next = dict["content"] ?? dict["text"] { return extractTip(next, depth: depth + 1) }
            return ""
        }
        if let string = element as? String {
            let trimmed = string.trimmingCharacters(in: .whitespacesAndNewlines)
            if trimmed.hasPrefix("[") || trimmed.hasPrefix("{") {
                if let data = string.data(using: .utf8), let parsed = try? JSONSerialization.jsonObject(with: data) {
                    return extractTip(parsed, depth: depth + 1)
                }
                return ""
            }
            return string
        }
        if let number = element as? NSNumber { return number.stringValue }
        return ""
    }

    static func parseChatTip(_ content: String) -> String {
        guard let data = content.data(using: .utf8), let root = try? JSONSerialization.jsonObject(with: data) else { return "" }
        return extractTip(root, depth: 0)
    }
}