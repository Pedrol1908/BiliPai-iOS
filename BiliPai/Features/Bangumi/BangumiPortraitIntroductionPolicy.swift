import Foundation

/// 上游 bangumi/ui/player/BangumiPortraitIntroduction.kt 的 Swift 对照：番剧竖屏简介区（紧凑 68dp/竖屏 115dp 海报、剧集横向列表、当前集高亮与点击跳转）。
let BANGUMI_COMPACT_POSTER_WIDTH_DP: Float = 68
let BANGUMI_PORTRAIT_POSTER_WIDTH_DP: Float = 115

struct BangumiPortraitIntroductionSpec: Equatable {
    var title: String
    var posterWidthDp: Float
    var episodeCount: Int
    var currentEpisodeIndex: Int
    var showsEpisodesRow: Bool
    var remembersScrollPosition: Bool = true
}

func resolveBangumiPortraitIntroductionSpec(title: String, episodeCount: Int, currentEpisodeIndex: Int, isPortraitLayout: Bool) -> BangumiPortraitIntroductionSpec {
    let count = max(episodeCount, 0)
    return BangumiPortraitIntroductionSpec(title: title, posterWidthDp: isPortraitLayout ? BANGUMI_PORTRAIT_POSTER_WIDTH_DP : BANGUMI_COMPACT_POSTER_WIDTH_DP, episodeCount: count, currentEpisodeIndex: min(max(currentEpisodeIndex, 0), max(count - 1, 0)), showsEpisodesRow: count > 0)
}

func resolveBangumiPortraitEpisodeContentDescription(index: Int, title: String) -> String {
    let trimmed = title.trimmingCharacters(in: .whitespacesAndNewlines)
    return trimmed.isEmpty ? "第 \(index + 1) 话" : "第 \(index + 1) 话 \(trimmed)"
}