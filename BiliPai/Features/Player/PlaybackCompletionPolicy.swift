import Foundation

/// 上游 PlaybackCompletionPolicy.kt 的 Swift 对照：播放完成行为、自动续播判定与重复模式。
enum PlaybackEndAction: Equatable { case stop, playNextInPlaylist, playNextInPlaylistLoop, repeatCurrent, autoContinue }
struct PlaybackEndResult<Identity: Equatable>: Equatable { let identity: Identity; let continued: Bool }

enum PlaybackCompletionPolicy {
    static let repeatModeOff = 0
    static let repeatModeOne = 1

    static func shouldSuppressPlaybackCompletionForCommentInteraction(commentInteractionActive: Bool) -> Bool { commentInteractionActive }

    static func shouldStopAfterCurrentPlayback(armedIdentity: (String, Int64)?, currentBvid: String, currentCid: Int64) -> Bool {
        guard let armedIdentity else { return false }
        return armedIdentity.0 == currentBvid && armedIdentity.1 == currentCid
    }

    static func resolvePlaybackEndAction(behavior: PlaybackCompletionBehavior, autoPlayEnabled: Bool, isExternalPlaylist: Bool, externalPlaylistAutoContinueEnabled: Bool, hasNextPage: Bool, hasNextSeasonEpisode: Bool) -> PlaybackEndAction {
        switch behavior {
        case .stopAfterCurrent: return .stop
        case .playInOrder: return .playNextInPlaylist
        case .repeatOne: return .repeatCurrent
        case .loopPlaylist: return .playNextInPlaylistLoop
        case .continueCurrentLogic:
            let shouldAutoContinue: Bool
            if hasNextPage { shouldAutoContinue = autoPlayEnabled }
            else if hasNextSeasonEpisode { shouldAutoContinue = autoPlayEnabled }
            else if isExternalPlaylist { shouldAutoContinue = externalPlaylistAutoContinueEnabled }
            else { shouldAutoContinue = false }
            return shouldAutoContinue ? .autoContinue : .stop
        }
    }

    static func resolvePlaybackCompletionRepeatMode(behavior: PlaybackCompletionBehavior, isInAudioMode: Bool = false) -> Int {
        if isInAudioMode { return repeatModeOff }
        return behavior == .repeatOne ? repeatModeOne : repeatModeOff
    }
}