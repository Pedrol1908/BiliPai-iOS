import Foundation

/// 上游 ContentSharePayload.kt 的 Swift 对照：分享身份/展示数据冻结、位置 URL 拼接与直播间分享卡片。
struct ContentSharePayload: Equatable {
    var key: String
    var title: String
    var url: String
    var cover: String = ""
    var author: String = ""
    var authorId: Int64 = 0
    var source: Int = 5
    var resourceId: Int64 = 0
    var dynamicType: Int? = nil
    var bvid: String = ""
    var messageCard: String? = nil
    var messageType: Int = 7
    var positionMs: Int64 = 0
    var replyOid: Int64 = 0
    var replyType: Int = 1

    func cardContent() -> String? { messageCard }
}

enum ContentSharePayloadPolicy {
    static func buildPositionShareUrl(url: String, positionMs: Int64) -> String {
        if positionMs <= 0 { return url }
        let wholeSeconds = positionMs / 1000
        let millis = positionMs % 1000
        var seconds = String(wholeSeconds)
        if millis > 0 {
            var fraction = String(millis).paddingLeft(toLength: 3, withPad: "0")
            while fraction.hasSuffix("0") { fraction.removeLast() }
            seconds += "." + fraction
        }
        let hashParts = url.split(separator: "#", maxSplits: 1, omittingEmptySubsequences: false).map(String.init)
        let base = hashParts.first ?? url
        let fragment = hashParts.count > 1 && !hashParts[1].isEmpty ? "#" + hashParts[1] : ""
        return base + (base.contains("?") ? "&" : "?") + "t=" + seconds + fragment
    }

    static func buildLiveSharePayload(roomId: Int64, title: String, cover: String = "", author: String = "", authorId: Int64 = 0) -> ContentSharePayload {
        let url = "https://live.bilibili.com/" + String(roomId)
        let resolvedTitle = title.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty ? "直播间" : title
        var card: [String: Any] = ["cover": cover, "sourceID": String(roomId), "title": title, "url": url, "authorID": String(authorId), "source": "直播", "desc": title, "author": author]
        let cardString: String? = (try? JSONSerialization.data(withJSONObject: card, options: [.sortedKeys])).flatMap { String(data: $0, encoding: .utf8) }
        return ContentSharePayload(key: "live:" + String(roomId), title: resolvedTitle, url: url, cover: cover, author: author, authorId: authorId, messageCard: cardString, messageType: 14)
    }
}

private extension String {
    func paddingLeft(toLength: Int, withPad pad: Character) -> String {
        if count >= toLength { return self }
        return String(repeating: String(pad), count: toLength - count) + self
    }
}