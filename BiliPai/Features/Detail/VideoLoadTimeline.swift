import Foundation

/// 上游 VideoLoadTimeline.kt 的 Swift 对照：视频加载阶段时间线记录。
enum VideoLoadStage: String, CaseIterable {
    case detailsReady, playURLReady, historyRequestStarted, historyRequestFinished, playbackDataReady, playerPrebufferRequested, entryPreparationReleased, playerPrepareRequested, firstFrame, relatedRequestStarted, relatedResult
}

final class VideoLoadTimeline {
    private let nowMs: () -> Int64
    private let lock = NSLock()
    private var requestToken: Int64 = -1
    private var startedAtMs: Int64 = 0
    private var stages = Set<VideoLoadStage>()
    private var entryClickNs: Int64?

    init(nowMs: @escaping () -> Int64) { self.nowMs = nowMs }

    func start(token: Int64, clickNs: Int64? = nil) {
        lock.lock(); defer { lock.unlock() }
        entryClickNs = clickNs
        requestToken = token
        startedAtMs = nowMs()
        stages.removeAll()
    }

    func clickFor(token: Int64) -> Int64? {
        lock.lock(); defer { lock.unlock() }
        return token == requestToken ? entryClickNs : nil
    }

    @discardableResult
    func mark(stage: VideoLoadStage, token: Int64) -> Int64? {
        lock.lock(); defer { lock.unlock() }
        if token != requestToken { return nil }
        if stage == .firstFrame && !stages.contains(.playerPrepareRequested) { return nil }
        if !stages.insert(stage).inserted { return nil }
        return max(nowMs() - startedAtMs, 0)
    }
}