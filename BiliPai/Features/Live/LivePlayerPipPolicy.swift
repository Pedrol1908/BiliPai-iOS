import Foundation

/// 上游 LivePlayerPipPolicy.kt 的 Swift 对照：直播画中画按钮与后台暂停策略。
enum LivePlayerPipPolicy {
    static let livePipMinSDK = 26

    static func shouldShowLivePipButton(sdkInt: Int = 26) -> Bool {
        sdkInt >= livePipMinSDK
    }

    static func shouldPauseLivePlaybackOnPause(isInPictureInPictureMode: Bool, isPipRequested: Bool, shouldKeepPlayingInBackground: Bool = false) -> Bool {
        if isInPictureInPictureMode || isPipRequested { return false }
        return !shouldKeepPlayingInBackground
    }
}
