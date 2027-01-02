import Foundation

/// 上游 widget/WatchLaterBangumiWidgetProvider.kt 的 Swift 对照：稍后再看·今日追番小组件（空 id 列表直接返回；选项变化与删除都按单个/批重算；删除时移除该 widget 的标签键并取消在飞任务、丢世代号；点击切换标签需合法 id 才保存并刷新；手动刷新无 id 时刷新全部；批刷新每次递增各 widget 世代号并取消旧任务，整体 8s 超时；刷新前先刷新服务会话并取初始隐私锁/登录态/账号，按缓存复用稍后再看与番剧列表；每个 widget 在世代号变化时放弃发布；快照含标签、隐私锁、切换时标签一致性；API31+ 使用 RemoteCollectionItems 原生可滚动列表；全事件驱动不轮询）。
let WATCH_LATER_WIDGET_PREFS_NAME = "watch_later_bangumi_widget"
let WATCH_LATER_WIDGET_ACTION_SWITCH_TAB = "ACTION_SWITCH_TAB"
let WATCH_LATER_WIDGET_ACTION_REFRESH = "ACTION_REFRESH"
let WATCH_LATER_WIDGET_EXTRA_TAB = "EXTRA_TAB"
let WATCH_LATER_WIDGET_REFRESH_TIMEOUT_MS = 8000
let WATCH_LATER_WIDGET_COLLECTIONS_MIN_SDK = 31

func resolveWidgetTabPrefsKeySpec(widgetId: Int) -> String {
    "watch_later_bangumi_tab_\(widgetId)"
}

func shouldRefreshWidgetOnOptionsChangedSpec(widgetId: Int) -> Bool {
    widgetId != -1
}

func shouldHandleWidgetTabSwitchSpec(widgetId: Int) -> Bool {
    widgetId != -1
}

func resolveWidgetRefreshTargetsSpec(widgetId: Int, allWidgetIds: [Int]) -> [Int] {
    widgetId != -1 ? [widgetId] : allWidgetIds
}

func shouldSkipWidgetWorkForStaleGenerationSpec(requestGen: Int64, latestGen: Int64) -> Bool {
    requestGen != latestGen
}

func resolveWidgetNextGenerationSpec(previous: Int64) -> Int64 {
    previous + 1
}

func resolveWidgetDeletedCleanupKeysSpec(widgetIds: [Int]) -> [String] {
    widgetIds.map { resolveWidgetTabPrefsKeySpec(widgetId: $0) }
}

func shouldPublishWidgetSnapshotSpec(generationMatches: Bool, tabMatches: Bool, privacyMatches: Bool, loggedInMatches: Bool) -> Bool {
    generationMatches && tabMatches && privacyMatches && loggedInMatches
}

func shouldUseWidgetRemoteCollectionSpec(sdkInt: Int) -> Bool {
    sdkInt >= WATCH_LATER_WIDGET_COLLECTIONS_MIN_SDK
}

func resolveWidgetRefreshTimeoutMsSpec() -> Int {
    WATCH_LATER_WIDGET_REFRESH_TIMEOUT_MS
}

func resolveWidgetSnapshotFlagsSpec(libraryProtected: Bool, loggedIn: Bool) -> (libraryProtected: Bool, loggedIn: Bool) {
    (libraryProtected, loggedIn)
}

func shouldFetchWidgetCachedLaterSpec(cachedLater: String?) -> Bool {
    cachedLater == nil
}

func shouldFetchWidgetCachedBangumiSpec(cachedBangumi: String?) -> Bool {
    cachedBangumi == nil
}

func resolveWidgetTabFromKeySpec(key: String?) -> String {
    (key ?? "").isEmpty ? "WATCH_LATER" : (key ?? "")
}

func shouldRefreshAfterTabSaveSpec(saved: Bool) -> Bool {
    saved
}

func resolveWidgetRefreshOnUpdateEmptySpec(widgetIdsEmpty: Bool) -> Bool {
    !widgetIdsEmpty
}

func resolveWidgetFeedItemCountSpec(kind: String, count: Int) -> Int {
    count < 0 ? 0 : count
}