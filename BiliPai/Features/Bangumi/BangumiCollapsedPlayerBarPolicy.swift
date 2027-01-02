import Foundation

/// 上游 bangumi/ui/player/BangumiCollapsedPlayerBar.kt 的 Swift 对照：番剧折叠播放条（返回、标题、播放/暂停、展开；固定高度与封面缩略图）。
struct BangumiCollapsedPlayerBarSpec: Equatable {
    var title: String
    var episodeLabel: String?
    var isPlaying: Bool
    var progress: Float
    var showsBack: Bool = true
    var showsExpand: Bool = true
    var barHeightDp: Float = 56
    var thumbWidthDp: Float = 96
}

func resolveBangumiCollapsedPlayerBarSpec(title: String, episodeLabel: String?, isPlaying: Bool, progress: Float) -> BangumiCollapsedPlayerBarSpec {
    let trimmed = title.trimmingCharacters(in: .whitespacesAndNewlines)
    return BangumiCollapsedPlayerBarSpec(title: trimmed.isEmpty ? "番剧播放" : trimmed, episodeLabel: episodeLabel?.isEmpty == false ? episodeLabel : nil, isPlaying: isPlaying, progress: min(max(progress, 0), 1))
}

func shouldExpandBangumiPlayerFromCollapsedBar(tapOnBody: Bool) -> Bool { tapOnBody }