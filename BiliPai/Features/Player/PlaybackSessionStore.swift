import Foundation

/// 上游 PlaybackSessionStore.kt 的 Swift 对照：播放会话当前媒体/请求令牌/屏蔽编码/续播建议/完成动作状态存储。
enum PlaybackSessionCompletionAction: Equatable {
    case stop, repeatCurrent, autoContinue, playNextInPlaylist, playNextInPlaylistLoop
}

struct PlaybackLoadRequestContext: Equatable {
    let request: PlaybackRequest
    let requestToken: Int64
    let subtitleToken: Int64
}

struct PlaybackSessionState: Equatable {
    var currentBvid: String = ""
    var currentCid: Int64 = 0
    var currentLoadRequestToken: Int64 = 0
    var subtitleLoadToken: Int64 = 0
    var currentRequest: PlaybackRequest? = nil
    var blockedVideoCodecs: Set<String> = []
    var resumeSuggestion: ResumePlaybackSuggestion? = nil
    var lastCompletionAction: PlaybackSessionCompletionAction? = nil
}

final class PlaybackSessionStore {
    private(set) var state: PlaybackSessionState

    init(initialState: PlaybackSessionState = PlaybackSessionState()) {
        self.state = initialState
    }

    func setResumeSuggestion(_ suggestion: ResumePlaybackSuggestion?) {
        state.resumeSuggestion = suggestion
    }

    func updateCurrentMedia(bvid: String? = nil, cid: Int64? = nil) {
        state.currentBvid = bvid ?? state.currentBvid
        state.currentCid = cid ?? state.currentCid
    }

    func clearCurrentMedia() {
        state.currentBvid = ""
        state.currentCid = 0
        state.currentRequest = nil
    }

    func setCurrentRequest(_ request: PlaybackRequest?) {
        state.currentRequest = request
    }

    func clearCurrentRequest() {
        setCurrentRequest(nil)
    }

    private func normalizeCodecFamilyKey(_ codec: String) -> String? {
        let trimmed = codec.trimmingCharacters(in: .whitespacesAndNewlines).lowercased()
        return trimmed.isEmpty ? nil : trimmed
    }

    func blockVideoCodec(_ codec: String) {
        guard let normalized = normalizeCodecFamilyKey(codec) else { return }
        state.blockedVideoCodecs.insert(normalized)
    }

    func setCurrentLoadRequestToken(_ token: Int64) {
        state.currentLoadRequestToken = token
    }

    func nextLoadRequestToken() -> Int64 {
        let next = state.currentLoadRequestToken + 1
        state.currentLoadRequestToken = next
        return next
    }

    func setSubtitleLoadToken(_ token: Int64) {
        state.subtitleLoadToken = token
    }

    func nextSubtitleToken() -> Int64 {
        let next = state.subtitleLoadToken + 1
        state.subtitleLoadToken = next
        return next
    }

    func beginLoadRequest(_ request: PlaybackRequest) -> PlaybackLoadRequestContext {
        let requestToken = nextLoadRequestToken()
        let subtitleToken = nextSubtitleToken()
        state.currentRequest = request
        state.currentBvid = request.bvid
        return PlaybackLoadRequestContext(request: request, requestToken: requestToken, subtitleToken: subtitleToken)
    }

    func clearResumeSuggestion() {
        setResumeSuggestion(nil)
    }

    func consumeResumeSuggestion() -> ResumePlaybackSuggestion? {
        let suggestion = state.resumeSuggestion
        state.resumeSuggestion = nil
        return suggestion
    }

    func recordCompletionAction(_ action: PlaybackSessionCompletionAction) {
        state.lastCompletionAction = action
    }
}