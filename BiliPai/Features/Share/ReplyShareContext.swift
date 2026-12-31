import Foundation

/// 上游 ReplyShareContext.kt 的 Swift 对照：评论所在内容身份与各业务类型分享 URL 构建。
struct ReplyShareContext: Equatable {
    var url: String
    var title: String = ""
    var cover: String = ""
    var page: Int = 1
}

enum ReplyShareContextPolicy {
    static func videoReplyShareContext(bvid: String, title: String = "", cover: String = "", page: Int = 1) -> ReplyShareContext? {
        let trimmed = bvid.trimmingCharacters(in: .whitespacesAndNewlines)
        if trimmed.isEmpty { return nil }
        return ReplyShareContext(url: "https://www.bilibili.com/video/" + trimmed, title: title, cover: cover, page: max(page, 1))
    }

    static func bangumiReplyShareContext(episodeId: Int64, title: String = "", cover: String = "") -> ReplyShareContext? {
        if episodeId <= 0 { return nil }
        return ReplyShareContext(url: "https://www.bilibili.com/bangumi/play/ep" + String(episodeId), title: title, cover: cover)
    }

    static func dynamicReplyShareContext(dynamicId: String, title: String = "动态", cover: String = "") -> ReplyShareContext? {
        let trimmed = dynamicId.trimmingCharacters(in: .whitespacesAndNewlines)
        if trimmed.isEmpty { return nil }
        return ReplyShareContext(url: "https://t.bilibili.com/" + trimmed, title: title, cover: cover)
    }

    static func articleReplyShareContext(articleId: Int64, title: String = "", cover: String = "") -> ReplyShareContext? {
        if articleId <= 0 { return nil }
        return ReplyShareContext(url: "https://www.bilibili.com/read/cv" + String(articleId), title: title, cover: cover)
    }

    static func bgmReplyShareContext(musicId: String, title: String = "", cover: String = "") -> ReplyShareContext? {
        let trimmed = musicId.trimmingCharacters(in: .whitespacesAndNewlines)
        if trimmed.isEmpty { return nil }
        return ReplyShareContext(url: "https://music.bilibili.com/h5/music-detail?music_id=" + percentEncodeAppParam(trimmed), title: title, cover: cover)
    }

    static func matchReplyShareContext(cid: Int64, title: String = "", cover: String = "") -> ReplyShareContext? {
        if cid <= 0 { return nil }
        return ReplyShareContext(url: "https://www.bilibili.com/h5/match/data/detail/" + String(cid), title: title, cover: cover)
    }

    static func commentDetailReplyShareContext(oid: Int64, type: Int, enterUri: String = "") -> ReplyShareContext? {
        let trimmed = enterUri.trimmingCharacters(in: .whitespacesAndNewlines)
        var resolvedUrl = trimmed
        if resolvedUrl.isEmpty {
            if oid <= 0 { resolvedUrl = "" }
            else {
                switch type {
                case 1: resolvedUrl = "https://www.bilibili.com/video/av" + String(oid)
                case 11, 17: resolvedUrl = "bilibili://following/detail/" + String(oid)
                case 12: resolvedUrl = "https://www.bilibili.com/read/cv" + String(oid)
                case 14: resolvedUrl = "https://www.bilibili.com/audio/au" + String(oid)
                case 27: resolvedUrl = "https://www.bilibili.com/h5/match/data/detail/" + String(oid)
                default: resolvedUrl = ""
                }
            }
        }
        if resolvedUrl.isEmpty && oid <= 0 { return nil }
        return ReplyShareContext(url: resolvedUrl, title: "")
    }
}