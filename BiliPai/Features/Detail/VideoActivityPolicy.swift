import Foundation

/// 上游 video/VideoActivity.kt 的 Swift 对照：视频播放页窗口（导航卡窗口需已有播放才托管播放、相邻窗口标记、官方卡会话 extra 存在性、根返回需开启并带会话 extra）。
let VIDEO_ACTIVITY_EXTRA_ADJACENT_WINDOW = "adjacent_window"
let VIDEO_ACTIVITY_TAG = "BiliPlayerActivity"

struct VideoActivityHostSpec: Equatable {
    var managesPlayback: Bool
    var isNavigationCardWindow: Bool
    var isAdjacentWindow: Bool
    var hasOfficialCardSession: Bool
    var usesOfficialCardReturnAtRoot: Bool
}

func resolveVideoActivityHostSpec(isNavigationCardWindow: Bool, navigationCardHasPlayback: Bool, isAdjacentWindow: Bool, sessionExtra: String?, officialCardReturnAtRoot: Bool, officialReturnMotionEnabled: Bool) -> VideoActivityHostSpec {
    let manages = !isNavigationCardWindow || navigationCardHasPlayback
    let hasSession = sessionExtra?.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty == false
    return VideoActivityHostSpec(managesPlayback: manages, isNavigationCardWindow: isNavigationCardWindow, isAdjacentWindow: isAdjacentWindow, hasOfficialCardSession: hasSession, usesOfficialCardReturnAtRoot: officialCardReturnAtRoot && officialReturnMotionEnabled && hasSession)
}