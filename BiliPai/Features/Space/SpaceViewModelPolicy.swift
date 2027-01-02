import Foundation

/// 上游 space/SpaceViewModel.kt 的 Swift 对照：个人空间 ViewModel 策略（九个子页签 VIDEO/AUDIO/ARTICLE/OPUS/SEASON_VIDEO/SERIES/UGC_SEASON/CHARGING_VIDEO/COMIC；状态 Loading 与 Success：用户信息、关系统计、UP 统计、充电与舰长摘要可空；视频与主页视频及计数、加载更多标记、视频加载完成版本、最近一页失败标记、分类与 selectedTid 默认 0 表示全部、排序默认 PUBDATE、合集与系列及其归档映射、创建与收藏的收藏夹；主页页签：置顶视频、公告、收藏夹与计数、投币/点赞/追番/漫画列表与计数、预约与预约忙碌 id 集合、勋章墙开关与数据、共同关注开关与列表及分页/有更多/加载中/已加载、资料操作进行中与资料提示；漫画列表与加载/已加载/错误；追番列表与总数/页码默认 1/有更多/已加载一次/最近失败；动态列表与 offset；音频分页大小 30）。
let SPACE_VIEW_MODEL_SPEC_AUDIO_PAGE_SIZE = 30

enum SpaceViewModelSpecSubTab: String, CaseIterable {
    case video = "VIDEO"
    case audio = "AUDIO"
    case article = "ARTICLE"
    case opus = "OPUS"
    case seasonVideo = "SEASON_VIDEO"
    case series = "SERIES"
    case ugcSeason = "UGC_SEASON"
    case chargingVideo = "CHARGING_VIDEO"
    case comic = "COMIC"
}

struct SpaceViewModelSpecStateFlags: Equatable {
    var loading: Bool = false
    var hasUserInfo: Bool = false
    var relationStatAvailable: Bool = false
    var upStatAvailable: Bool = false
    var chargeGroupAvailable: Bool = false
    var guardGroupAvailable: Bool = false
}

struct SpaceViewModelSpecPageState: Equatable {
    var videoCount: Int = 0
    var homeVideoCount: Int = 0
    var totalVideos: Int = 0
    var isLoadingMore: Bool = false
    var hasMoreVideos: Bool = true
    var videoPageLoadCompletionVersion: Int64 = 0
    var lastVideoPageLoadFailed: Bool = false
    var selectedTid: Int = 0
    var sortOrder: String = "PUBDATE"
    var seasonArchiveKeys: [Int64] = []
    var seriesArchiveKeys: [Int64] = []
    var createdFavoriteFolderCount: Int = 0
    var collectedFavoriteFolderCount: Int = 0
    var notice: String = ""
    var homeFavoriteFolderCount: Int = 0
    var homeCoinVideoCount: Int = 0
    var homeLikeVideoCount: Int = 0
    var homeBangumiCount: Int = 0
    var homeComicCount: Int = 0
    var reservationBusyIds: Set<Int64> = []
    var hasMedalWall: Bool = false
    var showFollowedUsers: Bool = false
    var followedUsersPage: Int = 1
    var hasMoreFollowedUsers: Bool = true
    var isLoadingFollowedUsers: Bool = false
    var hasLoadedFollowedUsers: Bool = false
    var isProfileActionRunning: Bool = false
    var profileNotice: String? = nil
    var isLoadingComics: Bool = false
    var hasLoadedComics: Bool = false
    var comicError: String? = nil
    var bangumiTotal: Int? = nil
    var bangumiPage: Int = 1
    var isLoadingBangumi: Bool = false
    var hasMoreBangumi: Bool = true
    var hasLoadedBangumiOnce: Bool = false
    var lastBangumiLoadFailed: Bool = false
    var dynamicOffset: String = ""
}

func resolveSpaceViewModelSpecSelectedTid(tid: Int?) -> Int {
    let value = tid ?? 0
    return value >= 0 ? value : 0
}

func shouldLoadMoreSpaceViewModelSpecVideos(isLoadingMore: Bool, hasMoreVideos: Bool) -> Bool {
    !isLoadingMore && hasMoreVideos
}

func shouldLoadMoreSpaceViewModelSpecBangumi(isLoading: Bool, hasMore: Bool) -> Bool {
    !isLoading && hasMore
}

func shouldLoadMoreSpaceViewModelSpecFollowedUsers(isLoading: Bool, hasMore: Bool) -> Bool {
    !isLoading && hasMore
}

func shouldShowSpaceViewModelSpecFollowedUsers(showFollowedUsers: Bool, followedCount: Int) -> Bool {
    showFollowedUsers && followedCount > 0
}

func resolveSpaceViewModelSpecNextPage(currentPage: Int, hasMore: Bool) -> Int {
    hasMore ? max(1, currentPage) + 1 : max(1, currentPage)
}

func shouldAllowSpaceViewModelSpecProfileAction(isProfileActionRunning: Bool, isLoggedIn: Bool) -> Bool {
    !isProfileActionRunning && isLoggedIn
}

func resolveSpaceViewModelSpecSortOrderLabel(isAscending: Bool) -> String {
    isAscending ? "PUBDATE" : "CLICK"
}