import Foundation

/// 上游 audio/library/ListenVideoLibraryDataSource.kt 的 Swift 对照：听视频收藏夹数据源与分页加载器（每页 20、请求最小间隔 600ms、预览补封面最多 8 个收藏夹、分页缓存 LRU 64 条；hasMore 按 totalCount>0 用 page*20<total 否则 size>=20；分页空/无新增报错文案；资源键 type:bvid|bv_id:season_id:id 去重；收藏夹请求串行并限速、成功才入缓存、整体失败移除最后请求页缓存；索引遇风控中止并把剩余收藏夹记失败；预览封面仅 id>0 且 cover 为空者，先取 info.cover 再取媒体封面随机一张）。
let LISTEN_VIDEO_PAGE_SIZE = 20
let LISTEN_VIDEO_REQUEST_INTERVAL_MILLIS: Int64 = 600
let LISTEN_VIDEO_PREVIEW_FOLDER_LIMIT = 8
let LISTEN_VIDEO_PAGE_CACHE_MAX_ENTRIES = 64
let LISTEN_VIDEO_ERR_FAV_PAGE_EMPTY = "收藏夹分页返回空数据，请稍后重试"
let LISTEN_VIDEO_ERR_FAV_PAGE_NO_NEW = "收藏夹分页没有新内容，请稍后重试"
let LISTEN_VIDEO_ERR_LIST_PAGE_NO_NEW = "列表分页没有新内容，已保留读取的曲目，请稍后重试"

func resolveListenVideoCollectedHasMoreSpec(totalCount: Int, page: Int, folderCount: Int) -> Bool {
    if totalCount > 0 { return page * LISTEN_VIDEO_PAGE_SIZE < totalCount }
    return folderCount >= LISTEN_VIDEO_PAGE_SIZE
}

func resolveListenVideoRequestDelayMsSpec(lastRequestAtMillis: Int64?, nowMillis: Int64, minimumIntervalMs: Int64 = LISTEN_VIDEO_REQUEST_INTERVAL_MILLIS) -> Int64 {
    guard let last = lastRequestAtMillis else { return 0 }
    let elapsed = max(nowMillis - last, 0)
    return max(minimumIntervalMs - elapsed, 0)
}

func shouldEvictListenVideoPageCacheSpec(entryCount: Int) -> Bool {
    entryCount > LISTEN_VIDEO_PAGE_CACHE_MAX_ENTRIES
}

func resolveListenVideoResourceKeySpec(type: Int, bvid: String, bvId: String, seasonId: Int64, id: Int64) -> String {
    let effectiveBvid = bvid.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty ? bvId : bvid
    return "\(type):\(effectiveBvid):\(seasonId):\(id)"
}

func shouldReportListenVideoEmptyPageSpec(hasMore: Bool, folderCount: Int) -> Bool {
    hasMore && folderCount == 0
}

func shouldReportListenVideoNoNewFoldersSpec(hasMore: Bool, hasNewFolderId: Bool) -> Bool {
    hasMore && !hasNewFolderId
}

func shouldReportListenVideoNoNewResourcesSpec(hasMore: Bool, previousSize: Int, newSize: Int) -> Bool {
    hasMore && newSize == previousSize
}

func shouldStopListenVideoPreviewLoopSpec(isFailure: Bool, isRiskControl: Bool) -> Bool {
    isFailure && isRiskControl
}

func resolveListenVideoPreviewTargetsSpec(folderIds: [Int64], folderCovers: [String]) -> [Int64] {
    Array(zip(folderIds, folderCovers).filter { $0.0 > 0 && $0.1.trimmingCharacters(in: .whitespaces).isEmpty }.map { $0.0 }.prefix(LISTEN_VIDEO_PREVIEW_FOLDER_LIMIT))
}

func resolveListenVideoAlbumPreviewCoverSpec(infoCover: String?, mediaCovers: [String], failedUrl: String) -> String? {
    let candidates = [infoCover ?? ""] + mediaCovers
    for raw in candidates {
        let trimmed = raw.trimmingCharacters(in: .whitespacesAndNewlines)
        if !trimmed.isEmpty && trimmed != failedUrl { return trimmed }
    }
    return nil
}

func resolveListenVideoIndexValidFolderIdsSpec(folderIds: [Int64]) -> [Int64] {
    folderIds.filter { $0 > 0 }
}

func resolveListenVideoIndexFailureBookkeepingSpec(index: Int, total: Int, isRiskControl: Bool) -> (markRemainingFailed: Bool, reportedCompleted: Int) {
    (isRiskControl, index + 1)
}

func resolveListenVideoAutoChapterKeySpec() -> String {
    "listen_video_index"
}