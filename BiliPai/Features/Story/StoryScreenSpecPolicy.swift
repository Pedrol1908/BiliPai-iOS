import Foundation

/// 上游 story/StoryScreen.kt 的 Swift 对照：竖屏故事流外壳（路由参数默认值、仅竖屏推荐偏好先取 peek 再订阅、竖屏帧比订阅并保留观察、互动事件分发到 toast/投币成功震动（要求主体与会话匹配）/关注分组弹窗/加载视频自动播放/收藏夹缓存失效；种子仅在 bvid 非空时构建；已选标签且偏好就绪时启动流、离开即停流，回到活跃且选中时重新核对并重启；竖屏信息流仅当偏好非空时构建；加载/筛选提示/加载失败/空/内容五态；会话 sessionId 变化重建分页并记录离开快照）。
let STORY_FILTERING_RESOURCE = "w15_story_filtering"
let STORY_LOAD_FAILED_RESOURCE = "w15_load_failed"
let STORY_EMPTY_RESOURCE = "w15_story_empty"
let STORY_FILTERING_ALPHA: Float = 0.78
let STORY_LOADING_SPACER_DP: Float = 12

struct StoryFeedSeedSpec: Equatable {
    let bvid: String
    let cid: Int64
    let cover: String
    let title: String
}

func resolveStoryFeedSeedSpec(bvid: String, cid: Int64, cover: String, title: String) -> StoryFeedSeedSpec? {
    bvid.trimmingCharacters(in: .whitespaces).isEmpty ? nil : StoryFeedSeedSpec(bvid: bvid, cid: cid, cover: cover, title: title)
}

func shouldStartStoryFeedSpec(isFeedEntrySelected: Bool, onlyVertical: Bool?) -> Bool {
    isFeedEntrySelected && onlyVertical != nil
}

func shouldStartStoryFeedOnResumeSpec(isActive: Bool, isFeedEntrySelected: Bool, onlyVertical: Bool?) -> Bool {
    isActive && isFeedEntrySelected && onlyVertical != nil
}

func shouldHandleStoryCoinHapticSpec(subjectMatches: Bool, accountMatches: Bool) -> Bool {
    subjectMatches && accountMatches
}

func resolveStoryBodyKindSpec(onlyVerticalReady: Bool, hasPortraitFeed: Bool, isLoading: Bool, error: String?) -> String {
    if !onlyVerticalReady || (!hasPortraitFeed && isLoading) { return "loading" }
    if !hasPortraitFeed && error != nil { return "error" }
    if !hasPortraitFeed { return "empty" }
    return "pager"
}

func shouldShowStoryFilteringHintSpec(onlyVertical: Bool?) -> Bool {
    onlyVertical == true
}

func resolveStoryErrorKindSpec(portraitFeedExists: Bool, error: String?) -> String {
    if portraitFeedExists { return "none" }
    return error != nil ? "error" : "empty"
}

func resolveStoryErrorRetryActionSpec() -> String {
    "refresh"
}

func resolveStoryLoadingTextResourceSpec(onlyVertical: Bool?) -> String? {
    onlyVertical == true ? STORY_FILTERING_RESOURCE : nil
}

func resolveStoryPortraitFeedSpec(onlyVertical: Bool?, itemCount: Int) -> String {
    onlyVertical == nil ? "pending" : (itemCount > 0 ? "ready" : "empty")
}

func resolveStoryExitSnapshotKeySpec(sessionId: Int) -> Int {
    sessionId
}

func resolveStorySeedKeySpec(bvid: String, cid: Int64, cover: String, title: String) -> String {
    "\(bvid)|\(cid)|\(cover)|\(title)"
}

func resolveStoryOnOpenVideoDetailArgsSpec(snapshot: (bvid: String, cid: Int64, cover: String, positionMs: Int64)?) -> (bvid: String, cid: Int64, cover: String, positionMs: Int64)? {
    snapshot
}