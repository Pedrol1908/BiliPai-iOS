import Foundation

/// 上游 DanmakuRenderPauseState.kt 的 Swift 对照：按渲染目标临时暂停弹幕。
final class DanmakuRenderPauseState<Target: Hashable> {
    private var pausedTargets = Set<Target>()

    @discardableResult
    func setPaused(target: Target, paused: Bool) -> Bool {
        if paused { return pausedTargets.insert(target).inserted }
        return pausedTargets.remove(target) != nil
    }

    func isRenderingEnabled(userEnabled: Bool, currentTarget: Target?) -> Bool {
        guard userEnabled else { return false }
        guard let currentTarget else { return true }
        return !pausedTargets.contains(currentTarget)
    }

    func detach(target: Target) { pausedTargets.remove(target) }
    func clear() { pausedTargets.removeAll() }
}