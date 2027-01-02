import Foundation

/// 上游 bangumi/BangumiPlayerScreen.kt 的 Swift 对照：番剧播放页（入口播放槽 BangumiPlayerSlot 复用播放器实例；rememberBangumiEntryPlayer 按上下文构建；入口加载占位 BangumiPlayerEntryLoading；Context.findActivity 沿 ContextWrapper 向上查找 Activity；播放提示浮层 BangumiPlayNoticeOverlay 展示会员/登录/付费等提示；BangumiAutoFullscreenEffect 在进入播放后自动切全屏；课程下载弹层 CourseDownloadSheet 由课程条目与下载状态驱动）。
struct BangumiPlayerScreenSpecSlot: Equatable {
    let playerKey: String
    let attachedEpisodeId: Int64?
    let isReleased: Bool
}

struct BangumiPlayerScreenSpecNotice: Equatable {
    let message: String
    let isVipRequired: Bool
    let isLoginRequired: Bool
    let canRetry: Bool
    let actionLabel: String?
}

struct BangumiPlayerScreenSpecCourseDownloadState: Equatable {
    let courseTitle: String
    let episodeCount: Int
    let downloadedCount: Int
    let isDownloading: Bool
}

func shouldCreateBangumiPlayerScreenSpecEntryPlayer(existingSlot: BangumiPlayerScreenSpecSlot?, seasonId: Int64, episodeId: Int64) -> Bool {
    guard let slot = existingSlot else { return true }
    return slot.playerKey != String(seasonId) + ":" + String(episodeId)
}

func resolveBangumiPlayerScreenSpecNotice(statusCode: Int, message: String) -> BangumiPlayerScreenSpecNotice? {
    if statusCode == 0 { return nil }
    if statusCode == 87009 {
        return BangumiPlayerScreenSpecNotice(message: message, isVipRequired: true, isLoginRequired: false, canRetry: false, actionLabel: "开通会员")
    }
    if statusCode == -101 {
        return BangumiPlayerScreenSpecNotice(message: message, isVipRequired: false, isLoginRequired: true, canRetry: false, actionLabel: "登录")
    }
    return BangumiPlayerScreenSpecNotice(message: message, isVipRequired: false, isLoginRequired: false, canRetry: true, actionLabel: "重试")
}

func shouldTriggerBangumiPlayerScreenSpecAutoFullscreen(playbackReady: Bool, isPreview: Bool, playbackStatus: Int) -> Bool {
    playbackReady && !isPreview && playbackStatus == 1
}

func shouldShowBangumiPlayerScreenSpecEntryLoading(slot: BangumiPlayerScreenSpecSlot?) -> Bool {
    slot == nil
}

func shouldShowBangumiPlayerScreenSpecCourseDownloadSheet(zipDownloaded: Bool, episodeCount: Int, hasCoursePayload: Bool) -> Bool {
    hasCoursePayload && !zipDownloaded && episodeCount > 0
}

func resolveBangumiPlayerScreenSpecCourseDownloadProgress(state: BangumiPlayerScreenSpecCourseDownloadState) -> Double {
    guard state.episodeCount > 0 else { return 0 }
    return min(max(Double(state.downloadedCount) / Double(state.episodeCount), 0), 1)
}