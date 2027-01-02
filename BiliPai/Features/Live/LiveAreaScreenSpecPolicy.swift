import Foundation

/// 上游 live/LiveAreaScreen.kt 的 Swift 对照：直播分区索引页（可按账号同步收藏标签 = 已登录 mid>0 且 access_token 非空；加载键 reload+账号身份：先取消保存任务、复位编辑/保存态、置加载并清两条错误，并发取分区索引与本地收藏标签，可同步时远端成功则覆盖并落本地、失败写 favoritesError（文案 w12_live_fav_tags_sync_failed），分区请求失败写 error（w12_live_tags_load_failed）并友好化文案，最后结束加载；分区为空时 pager 页数至少 1；结束编辑门控：保存中忽略，保存时记录收藏快照与账号，可同步则提交远端否则视为成功；pager 拖动中暂停其它交互）。
let LIVE_AREA_FAV_SYNC_FAILED_RESOURCE = "w12_live_fav_tags_sync_failed"
let LIVE_AREA_TAGS_LOAD_FAILED_RESOURCE = "w12_live_tags_load_failed"

func canSyncLiveFavoriteTagsSpec(mid: Int64?, accessToken: String?) -> Bool {
    (mid ?? 0) > 0 && !(accessToken ?? "").trimmingCharacters(in: .whitespaces).isEmpty
}

func resolveLiveAreaReloadKeySpec(reload: Int, accountMid: Int64?) -> String {
    "\(reload)|\(accountMid ?? 0)"
}

func resolveLiveAreaPagerPageCountSpec(areaCount: Int) -> Int {
    max(areaCount, 1)
}

func resolveLiveAreaErrorFallbackSpec(kind: String) -> String {
    kind == "favorites" ? LIVE_AREA_FAV_SYNC_FAILED_RESOURCE : LIVE_AREA_TAGS_LOAD_FAILED_RESOURCE
}

func shouldIgnoreLiveAreaStaleOwnerSpec(ownerMid: Int64?, currentMid: Int64?) -> Bool {
    ownerMid != currentMid
}

func resolveLiveAreaReloadResetStateSpec() -> (editing: Bool, saving: Bool, loading: Bool, error: String?, favoritesError: String?) {
    (false, false, true, nil, nil)
}

func shouldSkipLiveAreaFinishEditingSpec(saving: Bool) -> Bool {
    saving
}

func resolveLiveAreaFinishEditingCommitModeSpec(canSync: Bool) -> String {
    canSync ? "remote" : "localOnly"
}

func shouldPersistLiveAreaFavoritesLocallySpec(remoteSucceeded: Bool) -> Bool {
    remoteSucceeded
}

func shouldBlockLiveAreaPagerDuringDragSpec(pagerDragged: Bool) -> Bool {
    pagerDragged
}

func resolveLiveAreaFavoritesSnapshotSpec(favorites: [String]) -> [String] {
    favorites
}

func shouldCancelSaveJobOnReloadSpec() -> Bool {
    true
}

func resolveLiveAreaOwnerKeySpec(ownerMid: Int64?) -> Int64 {
    ownerMid ?? 0
}

func shouldFetchLiveAreaIndexOnReloadSpec() -> Bool {
    true
}

func resolveLiveAreaLoadingSequenceSpec() -> [String] {
    ["cancelSaveJob", "resetEditing", "startLoading", "fetchAreas", "loadLocalFavorites", "syncFavoritesIfPossible", "finishLoading"]
}

func resolveLiveAreaEditingEntryGuardSpec(isEditing: Bool, saving: Bool) -> Bool {
    isEditing && !saving
}

func resolveLiveAreaResultMessageSpec(saved: Bool) -> String {
    saved ? "saved" : "failed"
}

func resolveLiveAreaPagerSwipePrioritySpec() -> String {
    "verticalPriorityHorizontalPagerSwipe"
}

func shouldRecreateLiveAreaStateOnAccountChangeSpec(accountChanged: Bool) -> Bool {
    accountChanged
}

func resolveLiveAreaChildClickPayloadSpec(parentAreaId: Int, areaId: Int, title: String) -> (Int, Int, String) {
    (parentAreaId, areaId, title)
}

func resolveLiveAreaContainerClickFlagSpec(hasHandler: Bool) -> Bool {
    hasHandler
}