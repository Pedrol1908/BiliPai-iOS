import Foundation

/// 上游 video/viewmodel/VideoSupplementViewModel.kt 的 Swift 对照：详情补充信息（AI 摘要/笔记/标签/在线人数/UP 粉丝与投稿数）按视频主体快照隔离加载，主体切换取消旧任务。
struct VideoSupplementSeed: Equatable {
    var aiSummary: String? = nil
    var noteCount: Int = 0
    var tags: [String] = []
    var onlineCount: String = ""
    var ownerFollowerCount: Int? = nil
    var ownerVideoCount: Int? = nil
}

struct VideoSupplementUiState: Equatable {
    var subjectKey: String? = nil
    var visible: Bool = true
    var seed: VideoSupplementSeed = VideoSupplementSeed()
}

func applyVideoSupplementSeed(_ state: inout VideoSupplementUiState, subjectKey: String, seed: VideoSupplementSeed) -> Bool {
    if state.subjectKey == subjectKey { return false }
    state.subjectKey = subjectKey
    state.seed = seed
    return true
}

func shouldApplyVideoSupplementLoadResult(currentSubjectKey: String?, resultSubjectKey: String, cancelled: Bool) -> Bool {
    !cancelled && currentSubjectKey == resultSubjectKey
}

func resolveVideoSupplementVisible(visible: Bool) -> Bool { visible }