import Foundation

/// 上游 PortraitPlaybackAdvancePolicy.kt 的 Swift 对照：竖屏播放结束后下一页选择。
enum PortraitPlaybackEndAction: Equatable { case stop, repeatCurrent, autoContinue, playNextInPlaylist, playNextInPlaylistLoop }

enum PortraitPlaybackAdvancePolicy {
    static func resolveNextPageAfterPlaybackEnd(action: PortraitPlaybackEndAction, currentPage: Int, lastPage: Int) -> Int? {
        if lastPage < 0 { return nil }
        switch action {
        case .stop, .repeatCurrent: return nil
        case .autoContinue, .playNextInPlaylist:
            let next = min(currentPage + 1, lastPage)
            return next > currentPage ? next : nil
        case .playNextInPlaylistLoop:
            return currentPage < lastPage ? currentPage + 1 : 0
        }
    }
}