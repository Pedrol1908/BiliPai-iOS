import Foundation

/// 上游 video/usecase/ConfirmedPlaybackData.kt 的 Swift 对照：详情确认分 P 后观看进度与取流并行、起播前仍等待进度确认。
enum PlaybackDataLoadStage: String, Equatable {
    case playUrlReady = "PLAY_URL_READY"
    case historyRequestStarted = "HISTORY_REQUEST_STARTED"
    case historyRequestFinished = "HISTORY_REQUEST_FINISHED"
}

struct ConfirmedPlaybackData<Info: Equatable, PlayData: Equatable, History: Equatable, Selection: Equatable>: Equatable {
    var info: Info
    var playData: PlayData
    var history: History?
    var selection: Selection
    var supplementId: String? = nil
}

enum ConfirmedPlaybackError: Error, LocalizedError, Equatable {
    case playUrlUnavailable
    case noPlayableStream

    var errorDescription: String? {
        switch self {
        case .playUrlUnavailable: return "无法获取播放地址"
        case .noPlayableStream: return "播放地址为空"
        }
    }
}

/// 并行发起历史读取与取流；取流/选轨失败时取消历史任务；成功时等待历史返回后返回完整数据。
func loadConfirmedPlaybackData<Info: Equatable & Sendable, PlayData: Equatable & Sendable, History: Equatable & Sendable, Selection: Equatable & Sendable>(
    info: Info,
    cid: Int64,
    loadPlayData: @escaping () async -> (data: PlayData, supplementId: String?)?,
    loadHistory: @escaping (Info) async -> History?,
    selectPlayback: @escaping (PlayData) async -> Selection?,
    onStage: @escaping (PlaybackDataLoadStage) -> Void = { _ in },
    onPlaybackSelectionReady: @escaping (Int64, Selection) async -> Void = { _, _ in }
) async -> Result<ConfirmedPlaybackData<Info, PlayData, History, Selection>, ConfirmedPlaybackError> {
    let historyTask = Task { () -> History? in
        onStage(.historyRequestStarted)
        let value = await loadHistory(info)
        onStage(.historyRequestFinished)
        return value
    }
    guard let initial = await loadPlayData() else {
        historyTask.cancel()
        return .failure(.playUrlUnavailable)
    }
    onStage(.playUrlReady)
    // 同一分 P 只选一次轨道；预缓冲可立刻使用，正式播放仍等待观看历史账号的进度。
    guard let selection = await selectPlayback(initial.data) else {
        historyTask.cancel()
        return .failure(.noPlayableStream)
    }
    await onPlaybackSelectionReady(cid, selection)
    let history = await historyTask.value
    return .success(ConfirmedPlaybackData(info: info, playData: initial.data, history: history, selection: selection, supplementId: initial.supplementId))
}