import Foundation

/// 上游 FullscreenRelatedVisibility.kt 的 Swift 对照：全屏抽屉相关视频与队列可见性。
enum FullscreenRelatedVisibility {
    static func fullscreenDrawerRelatedVideos<T>(showRelatedPreference: Bool?, videos: [T]) -> [T] {
        showRelatedPreference == true ? videos : []
    }

    static func fullscreenDrawerQueuedPlaylist<T>(showRelatedPreference: Bool?, isExternalPlaylist: Bool, isUserEdited: Bool, queuedPlaylist: [T]) -> [T] {
        if showRelatedPreference == true || isExternalPlaylist || isUserEdited { return queuedPlaylist }
        return []
    }
}