import Foundation

/// 上游 share/ShareImageDocument.kt 的 Swift 对照：评论/动态分享图片文档模型与块装配（作者、文本、图片、投票、卡片、转发）。
enum ShareImageBlock: Equatable {
    case text(text: String, heading: Bool, emotes: [String: String])
    case image(url: String)
    case author(name: String, avatar: String, metadata: String)

    static func makeText(_ text: String, heading: Bool = false, emotes: [String: String] = [:]) -> ShareImageBlock {
        .text(text: text, heading: heading, emotes: emotes)
    }

    static func makeImage(_ url: String) -> ShareImageBlock {
        .image(url: url)
    }

    static func makeAuthor(_ name: String, avatar: String, metadata: String = "") -> ShareImageBlock {
        .author(name: name, avatar: avatar, metadata: metadata)
    }
}

struct ShareImageDocument: Equatable {
    let key: String
    let title: String
    let url: String
    let blocks: [ShareImageBlock]
}

struct ShareImageReplyNote: Equatable {
    var summary: String
    var images: [String]

    init(summary: String = "", images: [String] = []) {
        self.summary = summary
        self.images = images
    }
}

struct ShareImageReplyContext: Equatable {
    var title: String
    var cover: String
    var shareUrl: String

    init(title: String = "", cover: String = "", shareUrl: String = "") {
        self.title = title
        self.cover = cover
        self.shareUrl = shareUrl
    }
}

/// 评论分享文档：key 为 reply:oid:rpid，标题“评论”，依次装配作者、正文（含表情合并）、图片、笔记、投票与上下文。
func buildReplyShareDocument(oid: Int64, rpid: Int64, uname: String, avatar: String, metadata: String = "", message: String, emotes: [String: String] = [:], contentEmotes: [String: String] = [:], pictures: [String] = [], note: ShareImageReplyNote? = nil, voteTitle: String? = nil, context: ShareImageReplyContext? = nil) -> ShareImageDocument {
    var mergedEmotes = emotes
    for (key, value) in contentEmotes { mergedEmotes[key] = value }
    var blocks: [ShareImageBlock] = []
    blocks.append(.author(name: uname, avatar: avatar, metadata: metadata))
    blocks.append(.text(text: message, heading: false, emotes: mergedEmotes))
    for picture in pictures { blocks.append(.image(url: picture)) }
    if let note = note {
        if !note.summary.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty && note.summary != message {
            blocks.append(.text(text: note.summary, heading: false, emotes: [:]))
        }
        for image in note.images { blocks.append(.image(url: image)) }
    }
    if let voteTitle = voteTitle {
        blocks.append(.text(text: "投票：\(voteTitle)", heading: false, emotes: [:]))
    }
    if let context = context {
        if !context.title.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty {
            blocks.append(.text(text: context.title, heading: true, emotes: [:]))
        }
        if !context.cover.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty {
            blocks.append(.image(url: context.cover))
        }
    }
    return ShareImageDocument(key: "reply:\(oid):\(rpid)", title: "评论", url: context?.shareUrl ?? "", blocks: blocks)
}

struct ShareImageOpusBlock: Equatable {
    enum Kind: Equatable {
        case image(url: String)
        case text(text: String, emotes: [String: String])
        case linkCard(title: String, cover: String, description: String)
        case divider
        case heading(text: String)
        case plainText(String)
    }

    let kind: Kind

    var plainText: String {
        switch kind {
        case .text(let text, _): return text
        case .heading(let text): return text
        case .plainText(let text): return text
        case .linkCard(let title, _, _): return title
        case .divider: return "────────────────"
        case .image: return ""
        }
    }

    var isHeading: Bool {
        if case .heading = kind { return true }
        return false
    }
}

struct ShareImageCard: Equatable {
    var title: String
    var cover: String
    var description: String

    init(title: String = "", cover: String = "", description: String = "") {
        self.title = title
        self.cover = cover
        self.description = description
    }
}

/// 动态分享的轻量输入模型（对应 DynamicItem.modules.module_author + module_dynamic + major）。
final class ShareImageDynamicInput {
    let idStr: String
    var authorName: String? = nil
    var authorFace: String = ""
    var pubTime: String = ""
    var opusTitle: String? = nil
    var opusBlocks: [ShareImageOpusBlock] = []
    var opusSummary: String = ""
    var opusSummaryEmotes: [String: String] = [:]
    var opusPics: [String] = []
    var descText: String = ""
    var descEmotes: [String: String] = [:]
    var drawPics: [String] = []
    var cards: [ShareImageCard] = []
    var liveRcmdContent: String? = nil
    var noneTips: String? = nil
    var orig: ShareImageDynamicInput? = nil

    init(idStr: String) {
        self.idStr = idStr
    }
}

/// 动态分享文档：key 为 dynamic:id_str，标题“动态”，URL 为 t.bilibili.com 动态页，递归装配转发内容并防环。
func buildDynamicShareDocument(_ item: ShareImageDynamicInput) -> ShareImageDocument {
    var blocks: [ShareImageBlock] = []
    var visited = Set<String>()

    func appendCard(_ card: ShareImageCard) {
        if !card.title.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty {
            blocks.append(.text(text: card.title, heading: true, emotes: [:]))
        }
        if !card.cover.isEmpty { blocks.append(.image(url: card.cover)) }
        if !card.description.isEmpty { blocks.append(.text(text: card.description, heading: false, emotes: [:])) }
    }

    func appendDynamic(_ current: ShareImageDynamicInput) {
        if visited.contains(current.idStr) { return }
        visited.insert(current.idStr)
        if let name = current.authorName {
            blocks.append(.author(name: name, avatar: current.authorFace, metadata: current.pubTime))
        }
        if let title = current.opusTitle, !title.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty {
            blocks.append(.text(text: title, heading: true, emotes: [:]))
        }
        if !current.opusBlocks.isEmpty {
            for block in current.opusBlocks {
                switch block.kind {
                case .image(let url):
                    blocks.append(.image(url: url))
                case .text(let text, let emotes):
                    blocks.append(.text(text: text, heading: false, emotes: emotes))
                case .linkCard(let title, let cover, let description):
                    blocks.append(.text(text: title, heading: true, emotes: [:]))
                    if !cover.isEmpty { blocks.append(.image(url: cover)) }
                    if !description.isEmpty { blocks.append(.text(text: description, heading: false, emotes: [:])) }
                case .divider:
                    blocks.append(.text(text: "────────────────", heading: false, emotes: [:]))
                case .heading(let text):
                    blocks.append(.text(text: text, heading: true, emotes: [:]))
                case .plainText(let text):
                    blocks.append(.text(text: text, heading: false, emotes: [:]))
                }
            }
        } else {
            let desc = current.descText.trimmingCharacters(in: .whitespacesAndNewlines)
            let body = desc.isEmpty ? current.opusSummary : current.descText
            if !body.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty {
                var emotes = current.descEmotes
                for (key, value) in current.opusSummaryEmotes { emotes[key] = value }
                blocks.append(.text(text: body, heading: false, emotes: emotes))
            }
            var seen = Set<String>()
            for url in current.drawPics + current.opusPics where seen.insert(url).inserted {
                blocks.append(.image(url: url))
            }
        }
        for card in current.cards { appendCard(card) }
        if let live = current.liveRcmdContent,
           let data = live.data(using: .utf8),
           let root = (try? JSONSerialization.jsonObject(with: data)) as? [String: Any] {
            let info = (root["live_play_info"] as? [String: Any]) ?? root
            let title = (info["title"] as? String) ?? ""
            let cover = (info["cover"] as? String) ?? ""
            let uname = (info["uname"] as? String) ?? ""
            appendCard(ShareImageCard(title: title, cover: cover, description: uname))
        }
        if let tips = current.noneTips {
            blocks.append(.text(text: tips, heading: false, emotes: [:]))
        }
        if let orig = current.orig {
            blocks.append(.text(text: "转发内容", heading: true, emotes: [:]))
            appendDynamic(orig)
        }
    }

    appendDynamic(item)
    return ShareImageDocument(key: "dynamic:\(item.idStr)", title: "动态", url: "https://t.bilibili.com/\(item.idStr)", blocks: blocks)
}