import Foundation

/// 上游 audio/viewmodel/ListenVideoViewModel.kt 的 Swift 对照：听视频库 ViewModel（状态默认 generation 0、默认已登录 true、非加载非索引、已索引与总收藏夹计数 0、默认分区 PLAYLISTS、歌单/专辑/歌手与选中曲目空、选中屏蔽计数 0、详情错误与列表错误空、失败收藏夹集合空；内部持有刷新/预览/专辑预览/索引/详情/后台裁剪任务，后台与页面暂停标记，已加载 mid、是否收藏夹加载中，拥有与收藏的收藏夹列表，已请求专辑封面映射与尝试 URL 记录，专辑预览是否被拦截，索引资源列表与已索引收藏夹集合、索引是否完成、原始选中曲目与最近详情标题/专辑季 id/详情请求；账号作用域请求与后台内存裁剪监听；分区是否由用户手动选择决定账号切换后是否需重载）。
let LISTEN_VIDEO_DEFAULT_SECTION = "PLAYLISTS"

struct ListenVideoUiStateSpec: Equatable {
    var generation: Int64 = 0
    var isLoggedIn: Bool = true
    var isLoading: Bool = false
    var isIndexing: Bool = false
    var indexedFolderCount: Int = 0
    var totalFolderCount: Int = 0
    var section: String = "PLAYLISTS"
    var playlistCount: Int = 0
    var albumCount: Int = 0
    var artistCount: Int = 0
    var selectedTitle: String = ""
    var selectedTrackCount: Int = 0
    var selectedBlacklistedCount: Int = 0
    var isDetailLoading: Bool = false
    var detailError: String? = nil
    var failedFolderIds: [Int64] = []
    var error: String? = nil
}

func resolveListenVideoInitialStateSpec() -> ListenVideoUiStateSpec {
    ListenVideoUiStateSpec()
}

func shouldStartListenVideoRefreshSpec(backgroundPaused: Bool, pagePaused: Bool) -> Bool {
    !backgroundPaused && !pagePaused
}

func shouldReloadListenVideoOnAccountChangeSpec(loadedMid: Int64, currentMid: Int64) -> Bool {
    loadedMid != currentMid
}

func shouldResetListenVideoOnAccountSwitchSpec(accountChanged: Bool) -> Bool {
    accountChanged
}

func resolveListenVideoIndexProgressSpec(indexed: Int, total: Int) -> (indexed: Int, total: Int) {
    (max(indexed, 0), max(total, 0))
}

func resolveListenVideoBlacklistFilteredCountSpec(totalTracks: Int, selected: Int) -> (selected: Int, blacklisted: Int) {
    (max(selected, 0), max(totalTracks - selected, 0))
}

func shouldAllowListenVideoDetailLoadSpec(isIndexing: Bool, hasRequest: Bool) -> Bool {
    !isIndexing && hasRequest
}

func shouldUseListenVideoSectionOverrideSpec(hasUserSelectedSection: Bool, requestedSection: String) -> String {
    hasUserSelectedSection ? requestedSection : LISTEN_VIDEO_DEFAULT_SECTION
}

func shouldTrimListenVideoMemoryOnBackgroundSpec(enteredBackground: Bool) -> Bool {
    enteredBackground
}

func resolveListenVideoDetailErrorResourceSpec(isRiskControl: Bool) -> String {
    isRiskControl ? "w14_risk_control" : "w13_aud_list_page_no_new"
}

func shouldCacheListenVideoAlbumPreviewSpec(seasonId: Int64, attemptedUrl: String, currentCover: String) -> Bool {
    currentCover.isEmpty && attemptedUrl != "\(seasonId):\(currentCover)"
}

func shouldStopListenVideoAlbumPreviewSpec(blocked: Bool, failed: Bool) -> Bool {
    blocked || failed
}

func shouldLoadListenVideoDetailOnDemandSpec(selectedTitle: String, cachedDetail: Bool) -> Bool {
    !selectedTitle.isEmpty && !cachedDetail
}

func resolveListenVideoGenerationNextSpec(current: Int64) -> Int64 {
    current + 1
}

func shouldClearListenVideoSelectionOnAccountChangeSpec(accountChanged: Bool) -> Bool {
    accountChanged
}

func shouldKeepListenVideoBlacklistAppliedSpec(blockedBvidsEmpty: Bool) -> Bool {
    !blockedBvidsEmpty
}

func resolveListenVideoEmptyStateAfterIndexSpec(indexCompleted: Bool, trackCount: Int) -> String {
    if !indexCompleted { return "indexing" }
    return trackCount == 0 ? "empty" : "list"
}

func shouldSkipListenVideoPreviewWhileBackgroundSpec(backgroundPaused: Bool) -> Bool {
    backgroundPaused
}

func shouldReloadListenVideoAfterReturnSpec(needsAccountReload: Bool, isPageActive: Bool) -> Bool {
    needsAccountReload && isPageActive
}

func resolveListenVideoIndexedFolderKeySpec(roomId: Int64, folderId: Int64) -> String {
    "\(roomId):\(folderId)"
}

func shouldRetryListenVideoFailedFolderSpec(folderId: Int64, failedFolderIds: [Int64]) -> Bool {
    failedFolderIds.contains(folderId)
}

func resolveListenVideoSectionsSpec() -> [String] {
    ["PLAYLISTS", "ALBUMS", "ARTISTS"]
}