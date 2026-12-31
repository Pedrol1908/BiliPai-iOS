import Foundation

/// 上游 MessagePreviewParser.kt 的 Swift 对照：私信会话预览/分享卡/视频卡/专栏卡 JSON 解析与 BV 规范化。
struct MessageVideoCardPreview: Equatable {
    let title: String
    let bvid: String
    let cover: String
    let duration: Int64
    var targetUrl: String = ""
}

enum MessageCardKind: String, CaseIterable, Equatable {
    case video, article, bangumi, live, dynamic, image, share
    var label: String {
        switch self {
        case .video: return "视频"
        case .article: return "专栏"
        case .bangumi: return "番剧"
        case .live: return "直播"
        case .dynamic: return "动态"
        case .image: return "图片"
        case .share: return "分享"
        }
    }
    func localizedLabel() -> String { label }
}

struct MessageCardPreview: Equatable {
    let kind: MessageCardKind
    let title: String
    var subtitle: String = ""
    var cover: String = ""
    var targetUrl: String = ""
    var bvid: String = ""
    var duration: Int64 = 0
}

enum MessagePreviewParser {
    private static func parseJsonObject(_ content: String) -> [String: Any]? {
        guard let data = content.data(using: .utf8), let object = try? JSONSerialization.jsonObject(with: data) else { return nil }
        return object as? [String: Any]
    }

    private static func stringValue(_ value: Any?) -> String {
        if let string = value as? String { return string }
        if let number = value as? NSNumber { return number.stringValue }
        return ""
    }

    private static func string(_ json: [String: Any], _ key: String) -> String { stringValue(json[key]) }

    private static func firstString(_ json: [String: Any], _ keys: String...) -> String {
        for key in keys { let value = string(json, key); if !value.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty { return value } }
        return ""
    }

    private static func long(_ json: [String: Any], _ key: String) -> Int64 {
        if let number = json[key] as? NSNumber { return number.int64Value }
        if let text = json[key] as? String { return Int64(text) ?? 0 }
        return 0
    }

    private static func int(_ json: [String: Any], _ key: String) -> Int {
        if let number = json[key] as? NSNumber { return number.intValue }
        if let text = json[key] as? String { return Int(text) ?? 0 }
        return 0
    }

    private static func videoTargetUrl(_ json: [String: Any]) -> String {
        firstString(json, "url", "jump_url", "jump_uri", "all_uri")
    }

    private static func videoBvid(_ json: [String: Any]) -> String {
        let bvid = string(json, "bvid")
        if !bvid.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty { return bvid }
        let aid = long(json, "aid") > 0 ? long(json, "aid") : (long(json, "id") > 0 ? long(json, "id") : nil)
        if let aid = aid { return BiliIdUtils.av2bv(aid: aid) }
        let url = videoTargetUrl(json)
        if let regex = try? NSRegularExpression(pattern: "BV[a-zA-Z0-9]{10}") {
            let ns = url as NSString
            if let match = regex.firstMatch(in: url, range: NSRange(location: 0, length: ns.length)) { return ns.substring(with: match.range) }
        }
        if let regex = try? NSRegularExpression(pattern: "av(\\d+)", options: [.caseInsensitive]) {
            let ns = url as NSString
            if let match = regex.firstMatch(in: url, range: NSRange(location: 0, length: ns.length)), match.numberOfRanges > 1, let r = Range(match.range(at: 1), in: url), let aid = Int64(url[r]) { return BiliIdUtils.av2bv(aid: aid) }
        }
        return ""
    }

    private static func resolveShareKind(_ source: Int) -> MessageCardKind {
        switch source {
        case 4: return .live
        case 5: return .video
        case 6: return .article
        case 7, 16, 17: return .bangumi
        case 11: return .dynamic
        default: return .share
        }
    }

    private static func parseTextContent(_ content: String) -> String {
        if !content.trimmingCharacters(in: .whitespacesAndNewlines).hasPrefix("{") { return content }
        guard let json = parseJsonObject(content) else { return content }
        let text = string(json, "content")
        return text.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty ? content : text
    }

    private static func parseShareCard(_ json: [String: Any]) -> MessageCardPreview? {
        let kind = resolveShareKind(int(json, "source"))
        let rawTitle = firstString(json, "title", "headline")
        let title = rawTitle.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty ? kind.label : rawTitle
        return MessageCardPreview(kind: kind, title: title, subtitle: firstString(json, "desc", "author"), cover: firstString(json, "thumb", "cover", "pic"), targetUrl: firstString(json, "url", "jump_url", "jump_uri", "all_uri"), bvid: kind == .video ? videoBvid(json) : "")
    }

    private static func parseSharePreview(_ content: String) -> String {
        guard let json = parseJsonObject(content) else { return "[分享]" }
        if let card = parseShareCard(json) { return card.kind.localizedLabel() + "：" + card.title }
        return "[分享]"
    }

    private static func parseArticleCard(_ json: [String: Any]) -> MessageCardPreview {
        var cover = firstString(json, "cover")
        if cover.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty, let images = json["image_urls"] as? [Any], let first = images.first { cover = stringValue(first) }
        let rawTitle = string(json, "title")
        let title = rawTitle.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty ? "专栏" : rawTitle
        return MessageCardPreview(kind: .article, title: title, subtitle: firstString(json, "summary", "author"), cover: cover, targetUrl: firstString(json, "url", "jump_url", "jump_uri"))
    }

    static func parseVideoCard(_ content: String) -> MessageVideoCardPreview? {
        guard let json = parseJsonObject(content) else { return nil }
        let bvid = videoBvid(json)
        let cover = string(json, "cover")
        let rawTitle = string(json, "title")
        let duration = long(json, "times")
        let title = rawTitle.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty ? (duration == 0 ? "内容已失效" : "视频") : rawTitle
        if title.isEmpty && bvid.isEmpty && cover.isEmpty { return nil }
        return MessageVideoCardPreview(title: title, bvid: bvid, cover: cover, duration: duration, targetUrl: videoTargetUrl(json))
    }

    static func parseMessageCard(_ content: String, msgType: Int) -> MessageCardPreview? {
        guard let json = parseJsonObject(content) else { return nil }
        switch msgType {
        case 7: return parseShareCard(json)
        case 11:
            guard let video = parseVideoCard(content) else { return nil }
            return MessageCardPreview(kind: .video, title: video.title, cover: video.cover, targetUrl: video.targetUrl, bvid: video.bvid, duration: video.duration)
        case 12: return parseArticleCard(json)
        case 13:
            let rawTitle = firstString(json, "title", "text")
            let title = rawTitle.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty ? "图片卡片" : rawTitle
            return MessageCardPreview(kind: .image, title: title, cover: firstString(json, "pic_url", "cover", "image"), targetUrl: firstString(json, "jump_url", "jump_uri", "url"))
        case 14:
            let kind = resolveShareKind(int(json, "source"))
            let rawTitle = firstString(json, "title", "headline")
            let title = rawTitle.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty ? "分享内容" : rawTitle
            return MessageCardPreview(kind: kind, title: title, subtitle: firstString(json, "desc", "author"), cover: firstString(json, "cover", "thumb"), targetUrl: videoTargetUrl(json), bvid: kind == .video ? videoBvid(json) : "")
        default: return nil
        }
    }

    static func parseSessionPreview(content: String?, msgType: Int) -> String {
        guard let content = content, !content.isEmpty else { return "" }
        switch msgType {
        case 1: return parseTextContent(content)
        case 2: return "[图片]"
        case 5: return "[消息已撤回]"
        case 6: return "[表情]"
        case 7, 12, 13, 14:
            if let card = parseMessageCard(content, msgType: msgType) { return card.kind.label + "：" + card.title }
            return parseSharePreview(content)
        case 10: return "[通知]"
        case 11:
            if let video = parseVideoCard(content) { return "视频：" + video.title }
            return "[视频]"
        default: return "[消息]"
        }
    }
}