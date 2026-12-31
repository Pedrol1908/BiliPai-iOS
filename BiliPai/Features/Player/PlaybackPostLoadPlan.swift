import Foundation

/// 上游 PlaybackPostLoadPlan.kt 的 Swift 对照：播放加载后各附属任务的延迟计划。
enum PlaybackPostLoadTask: Int, CaseIterable {
    case playerInfo, refreshDeferredSignals, loadFollowingMids, ownerStats, videoTags, onlineCount, heartbeat, pluginOnVideoLoad, startPluginCheck
}
struct PlaybackPostLoadTaskSpec: Equatable { let task: PlaybackPostLoadTask; let delayMs: Int64 }

enum PlaybackPostLoadPlan {
    static func buildPlaybackPostLoadPlan(isLoggedIn: Bool) -> [PlaybackPostLoadTaskSpec] {
        var plan: [PlaybackPostLoadTaskSpec] = [
            .init(task: .playerInfo, delayMs: 150),
            .init(task: .ownerStats, delayMs: 450),
            .init(task: .videoTags, delayMs: 0),
            .init(task: .heartbeat, delayMs: 900),
            .init(task: .pluginOnVideoLoad, delayMs: 900),
            .init(task: .startPluginCheck, delayMs: 1200)
        ]
        if isLoggedIn {
            plan.append(.init(task: .refreshDeferredSignals, delayMs: 0))
            plan.append(.init(task: .loadFollowingMids, delayMs: 450))
        }
        plan.append(.init(task: .onlineCount, delayMs: 1500))
        return plan.sorted { lhs, rhs in
            if lhs.delayMs != rhs.delayMs { return lhs.delayMs < rhs.delayMs }
            return lhs.task.rawValue < rhs.task.rawValue
        }
    }
}