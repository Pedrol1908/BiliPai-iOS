import Foundation

/// 上游 PlaybackOrderSelectionSheetPolicy.kt 的 Swift 对照：播放顺序选项顺序。
enum PlaybackCompletionBehavior: String, CaseIterable, Identifiable {
    case stopAfterCurrent, playInOrder, repeatOne, loopPlaylist, continueCurrentLogic
    var id: String { rawValue }
}

let playerPlaybackOrderOptions: [PlaybackCompletionBehavior] = [.stopAfterCurrent, .playInOrder, .repeatOne, .loopPlaylist, .continueCurrentLogic]