import Foundation

/// 上游 dynamic/components/DynamicUpUpdateWindowSheet.kt 的 Swift 对照：动态 UP 主更新窗口弹层（输入含全部时间线与视频时间线及各自是否还有更多、关注用户列表与加载中标记、已置顶更新 UP mid 集合、关注分组与选中分组 tag 与其成员 mid 集（可空）及加载标记、时间线扫描状态；回调 选择关注分组（可空）、扫描时间线（请求类型/目标起始秒/最大页数）、取消扫描、选择作者（uid + 是否偏好视频页签）、关闭；打开时刻以 remember 记录现在毫秒；预设初始为 LAST_24_HOURS 且可改自定义范围；预设范围由 resolvePresetUpdateWindowRange 解析；摘要由 buildDynamicUpUpdateWindowSummary 生成；紧凑日期与时间戳分别由 formatUpdateWindowCompactDate/formatUpdateWindowTimestamp 格式；默认批量页数常量 DYNAMIC_UPDATE_WINDOW_DEFAULT_BATCH_PAGES；最早时间戳由 resolveOldestTimelineTimestampSec 计算；状态页签为 DynamicUpUpdateStatusTab、内容范围 DynamicUpUpdateContentScope；面板带 LinearProgressIndicator 扫描进度、LazyRow 预设与关注分组片、LazyColumn 条目列表与搜索框）。
let DYNAMIC_UPDATE_WINDOW_DEFAULT_PRESET = "LAST_24_HOURS"
let DYNAMIC_UPDATE_WINDOW_SUMMARY_HEADER_RESOURCE = "w11_dyn_update_window_title"

func resolveUpdateWindowInitialPresetSpec() -> String {
    DYNAMIC_UPDATE_WINDOW_DEFAULT_PRESET
}

func shouldShowUpdateWindowScanProgressSpec(scanStateActive: Bool) -> Bool {
    scanStateActive
}

func shouldAllowUpdateWindowScanSpec(isLoadingFollowings: Bool, isLoadingGroupMembers: Bool) -> Bool {
    !isLoadingFollowings && !isLoadingGroupMembers
}

func resolveUpdateWindowScanMaxPagesSpec(defaultBatchPages: Int, hasMore: Bool) -> Int {
    hasMore ? max(defaultBatchPages, 1) : 1
}

func shouldCancelUpdateWindowScanSpec(isScanning: Bool) -> Bool {
    isScanning
}

func resolveUpdateWindowSelectedGroupTargetSpec(selectedGroupTagId: Int64?) -> (hasGroup: Bool, tagId: Int64) {
    (selectedGroupTagId != nil, selectedGroupTagId ?? 0)
}

func shouldPreferVideoTabForAuthorSpec(hasVideoTimeline: Bool) -> Bool {
    hasVideoTimeline
}

func shouldUseCustomRangeSpec(preset: String) -> Bool {
    preset == "CUSTOM"
}

func resolveUpdateWindowRangeStartSecSpec(nowMs: Int64, presetStartSec: Int64) -> Int64 {
    presetStartSec > 0 ? presetStartSec : nowMs / 1000
}

func shouldIncludeAllTimelineItemsSpec(hasMore: Bool, scanning: Bool) -> Bool {
    hasMore || scanning
}

func resolveUpdateWindowContentScopeKeySpec(selectedGroupTagId: Int64?, useVideoScope: Bool) -> String {
    "\(selectedGroupTagId.map(String.init) ?? "all")|\(useVideoScope ? "video" : "all")"
}

func resolveUpdateWindowDismissActionSpec() -> String {
    "dismiss"
}

func resolveUpdateWindowApproxOpenTimeSpec(nowMs: Int64) -> Int64 {
    nowMs
}

func shouldShowUpdateWindowEmptyStateSpec(summaryEntryCount: Int) -> Bool {
    summaryEntryCount == 0
}

func resolveUpdateWindowPageBatchCountSpec() -> String {
    "DYNAMIC_UPDATE_WINDOW_DEFAULT_BATCH_PAGES"
}

func shouldShowUpdateWindowGroupFilterSpec(groupCount: Int) -> Bool {
    groupCount > 0
}

func resolveUpdateWindowStatusTabKeysSpec() -> [String] {
    ["ALL", "UPDATED"]
}

func shouldIncludeUplistUpdatedMidsSpec(uid: Int64, uplistUpdateMids: Set<Int64>) -> Bool {
    uplistUpdateMids.contains(uid)
}

func shouldResolveOldestTimestampForScanSpec(allTimelineHasMore: Bool) -> Bool {
    allTimelineHasMore
}

func shouldStopUpdateWindowScanOnCancelSpec(cancelled: Bool) -> Bool {
    cancelled
}

func resolveUpdateWindowCompactDateSpec(epochSec: Int64, formatted: String) -> String {
    formatted
}

func shouldShowUpdateWindowAuthorChipSpec(followedCount: Int) -> Bool {
    followedCount > 0
}

func resolveUpdateWindowSearchPlaceholderResourceSpec() -> String {
    "search_hint"
}