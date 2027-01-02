import Foundation

/// 上游 bangumi/BangumiPlayerViewModel.kt 的 Swift 对照：番剧播放 ViewModel 策略（登录判定为存在会话 Cookie 或 access token，VIP 仅在已登录且缓存 VIP 或本季用户 VIP 时为真；缓存恢复门控要求请求季/集与已加载季/集一致、缓存视频与音频 URL 均非空且播放器已附加媒体项数为 0；播放器状态三态：Loading 与 Error(message, isVipRequired=false, isLoginRequired=false, canRetry=true) 以及 Success 含季详情/当前集/集索引/播放与音频 URL/画质与可接受画质及描述列表/缓存 DASH 与音频画质选项与回退原因/会员预览与已购/播放状态与错误/登录与 VIP 与点赞状态/投币数/收藏与稍后再看及忙碌标记/三连中标记/高能看点数据；收藏夹状态含剧集 id 与 aid、加载与保存标记、收藏夹列表、原始集合与已选集合；外部播放列表由季详情与实际集合并过滤 id>0 生成，标题回退顺序为短标题、长标题、第 N 集，封面回退季封面，时长毫秒转秒并不小于 0，起始索引找不到当前集时为 0）。

struct BangumiPlayerViewModelSpecAuthState: Equatable {
    let isLoggedIn: Bool
    let isVip: Bool
}

struct BangumiPlayerViewModelSpecPlaylistItem: Equatable {
    let bvid: String
    let title: String
    let cover: String
    let owner: String
    let durationSeconds: Int64
    let isBangumi: Bool
    let seasonId: Int64
    let epId: Int64
}

struct BangumiPlayerViewModelSpecExternalPlaylist: Equatable {
    let playlistItems: [BangumiPlayerViewModelSpecPlaylistItem]
    let startIndex: Int
}

struct BangumiPlayerViewModelSpecEpisode: Equatable {
    let id: Int64
    let bvid: String
    let title: String
    let longTitle: String
    let cover: String
    let durationMs: Int64
}

struct BangumiPlayerViewModelSpecFavoriteFoldersState: Equatable {
    let episodeId: Int64
    let aid: Int64
    var loading: Bool = true
    var saving: Bool = false
    var folderIds: [Int64] = []
    var original: Set<Int64> = []
    var selected: Set<Int64> = []
}

enum BangumiPlayerViewModelSpecStateName: String {
    case loading = "Loading"
    case success = "Success"
    case error = "Error"
}

struct BangumiPlayerViewModelSpecErrorInfo: Equatable {
    let message: String
    var isVipRequired: Bool = false
    var isLoginRequired: Bool = false
    var canRetry: Bool = true
}

func resolveBangumiPlayerViewModelSpecAuthState(hasSessionCookie: Bool, hasAccessToken: Bool, cachedIsVip: Bool, seasonUserVip: Bool) -> BangumiPlayerViewModelSpecAuthState {
    let isLoggedIn = hasSessionCookie || hasAccessToken
    let isVip = isLoggedIn && (cachedIsVip || seasonUserVip)
    return BangumiPlayerViewModelSpecAuthState(isLoggedIn: isLoggedIn, isVip: isVip)
}

func shouldRestoreBangumiPlayerViewModelSpecCachedPlayback(requestedSeasonId: Int64, requestedEpisodeId: Int64, loadedSeasonId: Int64, loadedEpisodeId: Int64, cachedVideoUrl: String?, cachedAudioUrl: String?, attachedPlayerMediaItemCount: Int) -> Bool {
    requestedSeasonId == loadedSeasonId && requestedEpisodeId == loadedEpisodeId && cachedVideoUrl?.isEmpty == false && cachedAudioUrl?.isEmpty == false && attachedPlayerMediaItemCount == 0
}

func resolveBangumiPlayerViewModelSpecEpisodeTitle(title: String, longTitle: String, episodeId: Int64) -> String {
    if !title.trimmingCharacters(in: .whitespaces).isEmpty { return title }
    if !longTitle.trimmingCharacters(in: .whitespaces).isEmpty { return longTitle }
    return "第" + String(episodeId) + "集"
}

func buildBangumiPlayerViewModelSpecExternalPlaylist(seasonId: Int64, seasonTitle: String, seasonCover: String, episodes: [BangumiPlayerViewModelSpecEpisode], currentEpisodeId: Int64) -> BangumiPlayerViewModelSpecExternalPlaylist? {
    let playable = episodes.filter { $0.id > 0 }
    guard seasonId > 0, !playable.isEmpty else { return nil }
    let items = playable.map { episode in
        BangumiPlayerViewModelSpecPlaylistItem(bvid: episode.bvid, title: resolveBangumiPlayerViewModelSpecEpisodeTitle(title: episode.title, longTitle: episode.longTitle, episodeId: episode.id), cover: episode.cover.isEmpty ? seasonCover : episode.cover, owner: seasonTitle, durationSeconds: max(0, episode.durationMs / 1_000), isBangumi: true, seasonId: seasonId, epId: episode.id)
    }
    let startIndex = playable.firstIndex { $0.id == currentEpisodeId } ?? 0
    return BangumiPlayerViewModelSpecExternalPlaylist(playlistItems: items, startIndex: startIndex)
}

func resolveBangumiPlayerViewModelSpecErrorInfo(message: String, statusCode: Int) -> BangumiPlayerViewModelSpecErrorInfo {
    BangumiPlayerViewModelSpecErrorInfo(message: message, isVipRequired: statusCode == 87009, isLoginRequired: statusCode == -101, canRetry: statusCode == -101 ? false : true)
}

func resolveBangumiPlayerViewModelSpecFavoriteSelection(original: Set<Int64>, selected: Set<Int64>) -> (hasChanges: Bool, added: Set<Int64>, removed: Set<Int64>) {
    (original != selected, selected.subtracting(original), original.subtracting(selected))
}