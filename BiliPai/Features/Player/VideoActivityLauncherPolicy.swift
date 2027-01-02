import Foundation

/// 上游 video/VideoActivityLauncher.kt 的 Swift 对照：独立视频窗口启动（相邻窗口参数、父会话键、每 Activity 在途打开任务取消、转场方式与方向应用）。
let VIDEO_EXTRA_ADJACENT_WINDOW = "video_adjacent_window"
let VIDEO_EXTRA_PARENT_SESSION = "video_parent_window_session"

struct VideoActivityLaunchSpec: Equatable {
    var bvid: String
    var isAdjacentWindow: Bool
    var parentSessionKey: String?
    var transitionMethod: String
    var appliesRequestedOrientation: Bool
    var windowSessionId: String
}

func resolveVideoActivityLaunchSpec(bvid: String, adjacent: Bool, parentSessionKey: String?, transitionMethod: String, requestOrientation: Bool = true) -> VideoActivityLaunchSpec {
    let session = parentSessionKey?.isEmpty == true ? nil : parentSessionKey
    return VideoActivityLaunchSpec(bvid: bvid, isAdjacentWindow: adjacent, parentSessionKey: session, transitionMethod: transitionMethod, appliesRequestedOrientation: requestOrientation, windowSessionId: session ?? UUID().uuidString)
}

func shouldCancelPreviousOpeningJob(activityHasPendingJob: Bool) -> Bool { activityHasPendingJob }
func shouldLaunchVideoWindowOnlyWhenResumed(isResumed: Bool) -> Bool { isResumed }