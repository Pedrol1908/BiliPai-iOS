import Foundation

/// 上游 VideoSharePolicy.kt 的 Swift 对照：视频分享负载/文案/卡片文件名/元信息行/目标应用/Activity 候选评分与首选好友入口。
let WECHAT_PACKAGE_NAME = "com.tencent.mm"
let QQ_PACKAGE_NAME = "com.tencent.mobileqq"

struct VideoSharePayload: Equatable {
    let title: String
    let bvid: String
    let coverUrl: String
    let url: String
    let text: String
    var upName: String = ""
    var playCountText: String = ""
    var page: Int = 1
    var positionMs: Int64 = 0
    var authorId: Int64 = 0
}

enum VideoShareTarget: Equatable {
    case bilibiliFriends, bilibiliDynamic, wechat, qq, copyLink, more
    var packageName: String? {
        switch self { case .wechat: return WECHAT_PACKAGE_NAME; case .qq: return QQ_PACKAGE_NAME; default: return nil }
    }
}

enum VideoShareStyle: Equatable { case link, card }

func resolveVideoShareRecipientIds(selectedIds: Set<Int64>, followingMids: [Int64], selfMid: Int64) -> [Int64] {
    var seen = Set<Int64>()
    var result: [Int64] = []
    for mid in followingMids where mid > 0 && mid != selfMid && selectedIds.contains(mid) {
        if seen.insert(mid).inserted { result.append(mid) }
    }
    return result
}

func buildVideoSharePayload(title: String, bvid: String, coverUrl: String = "", upName: String = "", playCountText: String = "", page: Int = 1, positionMs: Int64 = 0, authorId: Int64 = 0) -> VideoSharePayload {
    let cleanTitle = title.trimmingCharacters(in: .whitespacesAndNewlines)
    let cleanBvid = bvid.trimmingCharacters(in: .whitespacesAndNewlines)
    let fallbackTitle = cleanTitle.isEmpty ? cleanBvid : cleanTitle
    let url = "https://www.bilibili.com/video/" + cleanBvid + (page > 1 ? "?p=\(page)" : "")
    return VideoSharePayload(title: fallbackTitle, bvid: cleanBvid, coverUrl: coverUrl.trimmingCharacters(in: .whitespacesAndNewlines), url: url, text: "【\(fallbackTitle)】\n\(url)", upName: upName.trimmingCharacters(in: .whitespacesAndNewlines), playCountText: playCountText.trimmingCharacters(in: .whitespacesAndNewlines), page: max(page, 1), positionMs: max(positionMs, 0), authorId: authorId)
}

func resolveVideoShareCardMetaLine(_ payload: VideoSharePayload) -> String {
    var parts: [String] = []
    if !payload.upName.isEmpty { parts.append("UP主：" + payload.upName) }
    if !payload.playCountText.isEmpty { parts.append("播放：" + payload.playCountText) }
    return parts.joined(separator: "  ·  ")
}

func resolveVideoShareCardFileName(_ payload: VideoSharePayload) -> String {
    let rawTitle = payload.title.isEmpty ? (payload.bvid.isEmpty ? "video" : payload.bvid) : payload.title
    let allowed = CharacterSet(charactersIn: "._- 《》【】（）()、，。！？")
    var sanitized = String(rawTitle.map { ch -> Character in
        if ch.isLetter || ch.isNumber || allowed.contains(Unicode.Scalar(String(ch))!) { return ch }
        return "_"
    })
    sanitized = sanitized.trimmingCharacters(in: .whitespacesAndNewlines)
    sanitized = sanitized.replacingOccurrences(of: "\\s+", with: "_", options: .regularExpression)
    sanitized = String(sanitized.prefix(40)).trimmingCharacters(in: CharacterSet(charactersIn: "_"))
    if sanitized.isEmpty { sanitized = payload.bvid.isEmpty ? "video" : payload.bvid }
    return "BiliPai_share_card_\(sanitized).jpg"
}

func resolveVideoShareChooserTitle(_ payload: VideoSharePayload) -> String { "分享「\(payload.title)」" }

struct ShareActivityCandidate: Equatable {
    let packageName: String
    let className: String
    let label: String
}

private let shareExcludeLabelTokens = ["收藏", "电脑", "闪传", "传输", "空间", "朋友圈", "时间线", "卡包", "表情", "钱包", "Favorite", "Timeline", "TimeLine", "Flash", "Wallet"]
private let shareExcludeClassTokens = ["AddFavorite", "Favorite", "Fav", "Timeline", "TimeLine", "FlashTransfer", "QfileJump", "MyComputer", "Wallet", "QZone", "Qzone"]
private let shareFriendLabelTokens = ["发送给", "发给", "朋友", "好友", "聊天", "SendTo", "Send to", "Friend", "Chat"]
private let shareFriendClassTokens = ["SendToFriend", "ShareToFriend", "ShareImgUI", "SendToFriendUI", "JumpActivity", "ShareUI"]

private func containsAnyToken(_ value: String, _ tokens: [String]) -> Bool {
    tokens.contains { value.range(of: $0, options: .caseInsensitive) != nil }
}

func isExcludedShareActivity(_ candidate: ShareActivityCandidate) -> Bool {
    containsAnyToken(candidate.label, shareExcludeLabelTokens) || containsAnyToken(candidate.className, shareExcludeClassTokens)
}

func scoreShareActivityCandidate(_ candidate: ShareActivityCandidate) -> Int {
    if isExcludedShareActivity(candidate) { return 0 }
    var score = 1
    if containsAnyToken(candidate.label, shareFriendLabelTokens) { score += 12 }
    let simpleName = candidate.className.components(separatedBy: ".").last ?? candidate.className
    if containsAnyToken(candidate.className, shareFriendClassTokens) || containsAnyToken(simpleName, shareFriendClassTokens) { score += 10 }
    if simpleName.count <= 20 { score += 1 }
    return score
}

func resolvePreferredShareActivity(_ candidates: [ShareActivityCandidate]) -> ShareActivityCandidate? {
    var best: ShareActivityCandidate? = nil
    var bestScore = 0
    for candidate in candidates {
        let score = scoreShareActivityCandidate(candidate)
        if score > bestScore { best = candidate; bestScore = score }
    }
    return best
}