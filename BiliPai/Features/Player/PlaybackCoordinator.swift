import Foundation

/// 上游 PlaybackCoordinator.kt 的 Swift 对照：播完动作决策/执行、续播建议刷新与消费。
enum PlaybackCoordinatorAction: Equatable {
    case stop, repeatCurrent, autoContinue, playNextInPlaylist, playNextInPlaylistLoop
}

final class PlaybackCoordinator {
    private let sessionStore: PlaybackSessionStore

    init(sessionStore: PlaybackSessionStore) {
        self.sessionStore = sessionStore
    }

    private static func toSessionAction(_ action: PlaybackCoordinatorAction) -> PlaybackSessionCompletionAction {
        switch action {
        case .stop: return .stop
        case .repeatCurrent: return .repeatCurrent
        case .autoContinue: return .autoContinue
        case .playNextInPlaylist: return .playNextInPlaylist
        case .playNextInPlaylistLoop: return .playNextInPlaylistLoop
        }
    }

    func resolvePlaybackEnded(behavior: PlaybackCompletionBehavior, autoPlayEnabled: Bool, isExternalPlaylist: Bool, externalPlaylistAutoContinueEnabled: Bool, hasNextPage: Bool, hasNextSeasonEpisode: Bool) -> PlaybackCoordinatorAction {
        let action: PlaybackCoordinatorAction
        switch behavior {
        case .repeatOne: action = .repeatCurrent
        case .stopAfterCurrent: action = .stop
        case .loopPlaylist: action = .playNextInPlaylistLoop
        case .playInOrder:
            if isExternalPlaylist && !externalPlaylistAutoContinueEnabled { action = .stop }
            else if hasNextPage || hasNextSeasonEpisode { action = .autoContinue }
            else { action = .stop }
        case .continueCurrentLogic:
            if autoPlayEnabled && (hasNextPage || hasNextSeasonEpisode) { action = .autoContinue } else { action = .stop }
        }
        sessionStore.recordCompletionAction(PlaybackCoordinator.toSessionAction(action))
        return action
    }

    func executePlaybackEndAction(_ action: PlaybackCoordinatorAction, repeatCurrent: () -> Void, playNextInOrder: (Bool, Bool) -> Bool, playNextFromPlaylistLoop: (Bool, Bool) -> Bool, autoContinue: (Bool, Bool) -> Bool) -> Bool {
        switch action {
        case .stop: return false
        case .repeatCurrent: repeatCurrent(); return true
        case .playNextInPlaylist: return playNextInOrder(true, true)
        case .playNextInPlaylistLoop: return playNextFromPlaylistLoop(true, true)
        case .autoContinue: return autoContinue(true, true)
        }
    }

    func refreshResumeSuggestion(requestCid: Int64, loadedInfo: ResumeViewInfo, promptEnabled: Bool, hasPromptedBefore: (String) -> Bool, markPromptShown: (String) -> Void, progressLookup: (String, Int64) -> Int64) -> ResumePlaybackSuggestion? {
        let suggestion = ResumePlaybackPolicy.resolveResumePlaybackSuggestion(requestCid: requestCid, loadedInfo: loadedInfo, progressLookup: progressLookup)
        let shouldShow = ResumePlaybackPolicy.shouldShowResumePlaybackPrompt(suggestion: suggestion, promptEnabled: promptEnabled, hasPromptedBefore: hasPromptedBefore)
        let sessionSuggestion = shouldShow ? suggestion : nil
        if shouldShow, let suggestion = suggestion { markPromptShown(ResumePlaybackPolicy.resolveResumePlaybackPromptKey(suggestion)) }
        sessionStore.setResumeSuggestion(sessionSuggestion)
        return sessionSuggestion
    }

    func dismissResumeSuggestion() { sessionStore.clearResumeSuggestion() }
    func consumeResumeSuggestion() -> ResumePlaybackSuggestion? { sessionStore.consumeResumeSuggestion() }
}