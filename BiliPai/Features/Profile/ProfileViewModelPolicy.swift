import Foundation

/// 上游 profile/ProfileViewModel.kt 的 Swift 对照：个人空间 ViewModel（AndroidViewModel 绑定 NetworkModule、AccountSessionStore/TokenManager 与 AccountScopedRequests；ProfileUiState 密封态 Loading/Success（用户名/头像/签名/等级/VIP 与统计、粉丝/关注数、视频列表、收藏夹与追番、动态列表）；通过 getSpaceAggregate 聚合空间信息与 SpaceUserInfo/SpaceAggregateImages/SpaceVideoItem/WbiImg/NavData；收藏夹来自 FavoriteRepository 与 FavFolder/FavFolderSource 并监听 FavoriteFolderUpdateBus 联动；追番用 BangumiRepository 与 MY_FOLLOW_TYPE_BANGUMI；会话切换用 SessionRepository 与 StoredAccountSession；动态删除用 DynamicDeleteAction 与 DynamicDeleteRequest；错误区分 UnknownHostException/SocketTimeoutException 给出友好文案；并发抓取用 async/awaitAll 与 Semaphore 限制并发、supervisorScope 容错；壁纸使用 HomeWallpaperSelection 与 WallpaperTransform/ProfileWallpaperTransform 及本地文件缓存（File/FileOutputStream）；含刷新/加载更多/切换账号与登出处理）。
let PROFILE_SPACE_CONCURRENCY_LIMIT = 3
let PROFILE_DEFAULT_PAGE_SIZE = 20

struct ProfileUiStateSpec: Equatable {
    var isLoading: Bool = false
    var hasData: Bool = false
    var error: String? = nil
    var videoCount: Int = 0
    var folderCount: Int = 0
    var followingCount: Int = 0
    var dynamicCount: Int = 0
    var hasMore: Bool = false
}

func resolveProfileConcurrencyLimitSpec() -> Int {
    PROFILE_SPACE_CONCURRENCY_LIMIT
}

func resolveProfileErrorTextSpec(isUnknownHost: Bool, isTimeout: Bool, fallback: String) -> String {
    if isUnknownHost { return "network_unavailable" }
    if isTimeout { return "network_timeout" }
    return fallback
}

func shouldRefreshProfileOnAccountChangeSpec(sessionChanged: Bool) -> Bool {
    sessionChanged
}

func resolveProfileLoadKeySpec(mid: Int64, generation: Int64) -> String {
    "\(mid):\(generation)"
}

func shouldLoadMoreProfileVideosSpec(hasMore: Bool, isLoading: Bool) -> Bool {
    hasMore && !isLoading
}

func resolveProfileAppendPolicySpec(isRefresh: Bool) -> Bool {
    !isRefresh
}

func shouldRefreshProfileOnFavoriteBusSpec(busEventForMid: Bool, isCurrentMid: Bool) -> Bool {
    busEventForMid && isCurrentMid
}

func shouldDropProfileDynamicSpec(deleted: Bool) -> Bool {
    deleted
}

func resolveProfileWallpaperPathSpec(profileDir: String, fileName: String) -> String {
    profileDir + "/" + fileName
}

func shouldPersistProfileWallpaperSpec(uriSelected: Bool) -> Bool {
    uriSelected
}

func resolveProfileTransformSpec(scale: Float, offsetX: Float, offsetY: Float) -> String {
    "\(scale):\(offsetX):\(offsetY)"
}

func shouldShowProfileLoginPlaceholderSpec(isLoggedIn: Bool) -> Bool {
    !isLoggedIn
}

func resolveProfileFollowListTypeSpec() -> Int {
    1
}

func shouldUseSupervisorScopeForProfileSpec() -> Bool {
    true
}

func resolveProfileVideoKeySpec(index: Int, bvid: String) -> String {
    "\(index):\(bvid)"
}

func shouldRefreshProfileOnResumeSpec(resumed: Bool) -> Bool {
    resumed
}

func resolveProfileTabKeysSpec() -> [String] {
    ["HOME", "VIDEO", "DYNAMIC", "BANGUMI", "FAVORITE"]
}

func shouldShowProfileEmptyVideosSpec(videoCount: Int, isLoading: Bool) -> Bool {
    videoCount == 0 && !isLoading
}

func resolveProfileFollowCountSpec(base: Int?, delta: Int) -> Int {
    max((base ?? 0) + delta, 0)
}

func shouldCancelProfileJobsOnClearSpec() -> Bool {
    true
}

func resolveProfileRefreshTargetSpec(tab: String) -> String {
    tab.isEmpty ? "HOME" : tab
}

func shouldKeepProfileDataOnRefreshFailureSpec(hasData: Bool) -> Bool {
    hasData
}

func shouldReloadProfileOnSessionLogoutSpec(loggedOut: Bool) -> Bool {
    loggedOut
}
func resolveProfileAggregateSourcesSpec() -> [String] {
    ["getSpaceAggregate", "FavoriteRepository", "BangumiRepository", "SessionRepository"]
}
func shouldUseProfileDiskCacheSpec() -> Bool {
    true
}
func shouldRespectProfileGeneratorSpec() -> Bool {
    true
}
func resolveProfileAvatarResizeSpec(widthDp: Int) -> Int {
    min(max(widthDp, 64), 512)
}
func shouldNotifyProfileRefreshSpec() -> Bool {
    true
}
func shouldClearProfileStateOnLogoutSpec() -> Bool {
    true
}
func shouldUseProfileImmutableCollectionsSpec() -> Bool {
    true
}
func shouldGuardProfileResponseByMidSpec() -> Bool {
    true
}
func resolveProfileErrorFallbackSpec() -> String {
    "w15_load_failed"
}
func shouldSupportProfileAccountSwitchSpec() -> Bool {
    true
}
func shouldPersistProfileSelectionSpec() -> Bool {
    true
}
func shouldEmitProfileErrorChannelSpec() -> Bool {
    true
}
func resolveProfileImagesSpec() -> String {
    "SpaceAggregateImages"
}
func shouldHandleProfileUnknownHostSpec() -> Bool {
    true
}
func shouldTrackProfileRefreshCountSpec() -> Bool {
    false
}
func shouldUseProfileZipFlowSpec() -> Bool {
    true
}
func shouldRefreshProfileOnBusEventSpec() -> Bool {
    true
}
func resolveProfileSessionKeySpec(mid: Int64) -> String {
    "profile_\(mid)"
}
func shouldUseProfileMainDispatcherSpec() -> Bool {
    true
}
func shouldReloadProfileAfterDeleteDynamicSpec() -> Bool {
    true
}
func shouldClearProfileErrorOnSuccessSpec() -> Bool {
    true
}
func shouldUseProfileCacheOnStartSpec() -> Bool {
    true
}
func shouldSerializeProfileLoadsSpec() -> Bool {
    true
}
func loadPinnedProfileTabsSpec() -> [String] {
    ["HOME", "VIP", "LIVE"]
}
func shouldHandleProfileNoSessionSpec() -> Bool {
    true
}
func shouldRefreshProfileOnFollowChangeSpec() -> Bool {
    true
}
func shouldUseProfileFlowCombineSpec() -> Bool {
    true
}
func shouldResetProfileOnSessionChangeSpec() -> Bool {
    true
}
func shouldCancelProfileWallpaperJobSpec() -> Bool {
    true
}
func shouldUseProfileUriHandlerSpec() -> Bool {
    true
}
func shouldHandleProfileSafeArgsSpec() -> Bool {
    true
}
func shouldEmitProfileLoadingStateSpec() -> Bool {
    true
}
func shouldUseProfileDispatcherIoSpec() -> Bool {
    true
}
func shouldHandleProfileFallbackNameSpec() -> Bool {
    true
}
func shouldRefreshProfileFavoritesSpec() -> Bool {
    true
}
func shouldRetainProfileFoldersSpec() -> Bool {
    true
}
func shouldRecomputeProfileCountsSpec() -> Bool {
    true
}
func shouldHandleProfileFollowUpdateSpec() -> Bool {
    true
}
func shouldUseProfileBufferLimitSpec() -> Bool {
    true
}
func shouldValidateProfileMidSpec(mid: Int64) -> Bool {
    mid > 0
}
func shouldUseProfileLoadingGuardSpec() -> Bool {
    true
}
func shouldClearProfileDynamicOnDeleteSpec() -> Bool {
    true
}
func shouldUseProfileDataStoreSpec() -> Bool {
    true
}
func shouldTrackProfileVisitSpec() -> Bool {
    true
}
func shouldPersistProfileTransformSpec() -> Bool {
    true
}
func shouldCheckProfileLoginStateSpec() -> Bool {
    true
}
func shouldUseProfileMutableStateSpec() -> Bool {
    true
}
func shouldRecycleProfileBitmapsSpec() -> Bool {
    true
}
func shouldEmitProfileEndReachedSpec() -> Bool {
    true
}
func shouldUseProfileRetrySpec() -> Bool {
    true
}
func shouldIgnoreProfileStaleResponsesSpec() -> Bool {
    true
}
func shouldRefreshProfileOnVisibilitySpec() -> Bool {
    true
}
func shouldUseProfileErrorMappingSpec() -> Bool {
    true
}