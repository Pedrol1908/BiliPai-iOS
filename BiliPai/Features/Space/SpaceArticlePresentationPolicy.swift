import Foundation

/// 上游 SpaceArticlePresentationPolicy.kt 的 Swift 对照：空间专栏统计文本、Opus 封面框/封面选择/标题行数、文集计数与卡片角标统计。
let SPACE_OPUS_COVER_MIN_RATIO: Float = 0.68
let SPACE_OPUS_COVER_MAX_RATIO: Float = 2.7
let SPACE_OPUS_COVER_LONG_RATIO: Float = 2.6
let SPACE_OPUS_COLLECTION_COVER_ASPECT_RATIO: Float = 0.85

struct SpaceOpusCoverFrame: Equatable {
    let heightOverWidth: Float
    let alignToTop: Bool
}

enum SpaceOpusStatKind: Equatable {
    case like, play, read, comment, favorite, coin, other
}

struct SpaceOpusCardStat: Equatable {
    let text: String
    let kind: SpaceOpusStatKind
}

enum SpaceArticlePresentationPolicy {
    static func buildSpaceArticleStatsText(article: SpaceArticleItem, statFormatter: (Int64) -> String = { String($0) }) -> String {
        if let displayStats = article.displayStats {
            return displayStats.isEmpty ? "图文" : displayStats.joined(separator: " · ")
        }
        let viewCount = article.stats?.view?.value ?? 0
        let likeCount = article.stats?.like?.value ?? 0
        let viewText = viewCount > 0 ? statFormatter(Int64(viewCount)) + "阅读" : "—阅读"
        let likeText = statFormatter(Int64(likeCount)) + "点赞"
        return ["图文", viewText, likeText].joined(separator: " · ")
    }

    static func resolveSpaceOpusCoverFrame(width: Int, height: Int) -> SpaceOpusCoverFrame {
        if width <= 0 || height <= 0 { return SpaceOpusCoverFrame(heightOverWidth: 1, alignToTop: false) }
        let ratio = min(max(Float(height) / Float(width), SPACE_OPUS_COVER_MIN_RATIO), SPACE_OPUS_COVER_MAX_RATIO)
        return SpaceOpusCoverFrame(heightOverWidth: ratio, alignToTop: ratio >= SPACE_OPUS_COVER_LONG_RATIO)
    }

    static func resolveSpaceOpusCover(article: SpaceArticleItem, darkTheme: Bool) -> SpaceArticleCover? {
        if darkTheme, let dark = article.darkCover, let url = dark.url, !url.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty { return dark }
        let urls = article.imageUrls ?? []
        let url = urls.first(where: { !$0.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty }) ?? article.cover?.url ?? ""
        if url.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty { return nil }
        let measured = article.cover?.url == url ? article.cover : nil
        return SpaceArticleCover(url: url, width: measured?.width, height: measured?.height)
    }

    static func resolveSpaceOpusCardText(article: SpaceArticleItem) -> String {
        let title = article.titleValue ?? ""
        let chosen = title.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty ? (article.summary ?? "") : title
        return chosen.trimmingCharacters(in: .whitespacesAndNewlines)
    }

    static func resolveSpaceOpusTitleMaxLines(hasCover: Bool) -> Int { hasCover ? 4 : 6 }

    static func resolveVisibleSpaceOpusCollectionCount(total: Int, columns: Int, expanded: Bool) -> Int {
        if total <= 0 { return 0 }
        let row = max(columns, 1)
        return (!expanded && total > row) ? row : total
    }

    static func spaceOpusCollectionsNeedToggle(total: Int, columns: Int) -> Bool {
        total > max(columns, 1)
    }

    private static let statSuffixes: [(String, SpaceOpusStatKind)] = [
        ("点赞", .like), ("播放", .play), ("阅读", .read), ("评论", .comment), ("收藏", .favorite), ("硬币", .coin), ("弹幕", .other)
    ]

    private static func parseSpaceOpusStatLabel(_ raw: String) -> SpaceOpusCardStat? {
        let text = raw.trimmingCharacters(in: .whitespacesAndNewlines)
        if text.isEmpty { return nil }
        guard let match = statSuffixes.first(where: { text.hasSuffix($0.0) }) else { return SpaceOpusCardStat(text: text, kind: .other) }
        let number = String(text.dropLast(match.0.count)).trimmingCharacters(in: .whitespacesAndNewlines)
        if number.isEmpty { return nil }
        return SpaceOpusCardStat(text: number, kind: match.1)
    }

    static func resolveSpaceOpusCardStat(article: SpaceArticleItem, formatCount: (Int64) -> String = { String($0) }) -> SpaceOpusCardStat? {
        if let stats = article.displayStats {
            return stats.compactMap(parseSpaceOpusStatLabel).last
        }
        let likeCount = article.stats?.like?.value ?? 0
        if likeCount > 0 { return SpaceOpusCardStat(text: formatCount(Int64(likeCount)), kind: .like) }
        let viewCount = article.stats?.view?.value ?? 0
        if viewCount > 0 { return SpaceOpusCardStat(text: formatCount(Int64(viewCount)), kind: .read) }
        return nil
    }
}