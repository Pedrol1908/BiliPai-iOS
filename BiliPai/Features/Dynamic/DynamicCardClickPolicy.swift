import Foundation

/// 上游 dynamic/components/DynamicCardClickPolicy.kt 的 Swift 对照：动态卡片点击与展示（BV/av 解析、图文正文块去重、非详情最多 9 图预览、详情缩略/大图切换与 watchLater aid 提取）。
let DYNAMIC_CARD_CLICK_PREVIEW_MAX_IMAGES = 9

enum DynamicCardPrimaryActionSpec: Equatable {
    case openVideo(bvid: String)
    case openBangumi(seasonId: Int64, epId: Int64)
    case openArticle(articleId: Int64, title: String)
    case openDynamicDetail(dynamicId: String)
    case openLive(roomId: Int64, title: String, uname: String)
    case openUser(mid: Int64)
    case none
}

func resolveBvidFromRawVideoTarget(rawValue: String?) -> String? {
    let target = rawValue?.trimmingCharacters(in: .whitespacesAndNewlines) ?? ""
    if target.isEmpty { return nil }
    if let range = target.range(of: "BV[0-9A-Za-z]{10}", options: .regularExpression) {
        return String(target[range])
    }
    if let range = target.range(of: "av[0-9]+", options: .regularExpression) {
        return String(target[range])
    }
    return nil
}

func normalizeDynamicImageIdentity(_ rawUrl: String) -> String {
    let trimmed = rawUrl.trimmingCharacters(in: .whitespacesAndNewlines)
    if trimmed.lowercased().hasPrefix("http://") {
        return "https://" + trimmed.dropFirst("http://".count)
    }
    if trimmed.hasPrefix("//") { return "https:" + trimmed }
    return trimmed
}

func resolveDynamicImageIdentityDedup(_ urls: [String]) -> [String] {
    var seen = Set<String>()
    var result: [String] = []
    for url in urls {
        let trimmed = url.trimmingCharacters(in: .whitespacesAndNewlines)
        if trimmed.isEmpty { continue }
        if seen.insert(normalizeDynamicImageIdentity(trimmed)).inserted { result.append(trimmed) }
    }
    return result
}

func resolveDynamicOpusPreviewImageLimit(isDetail: Bool) -> Int? { isDetail ? nil : DYNAMIC_CARD_CLICK_PREVIEW_MAX_IMAGES }

func shouldRenderDynamicOpusBlocksAsFullBody(presentationBlockCount: Int, hasImageOrDividerImage: Bool, opusPicsCount: Int) -> Bool {
    presentationBlockCount > 0 && (hasImageOrDividerImage || opusPicsCount == 0)
}

func resolveDynamicDetailImageLayoutExpanded(isDetail: Bool, isExpanded: Bool) -> Bool { isDetail && isExpanded }

func toggleDynamicDetailImageLayout(_ current: String) -> String { current == "EXPANDED" ? "THUMBNAIL" : "EXPANDED" }