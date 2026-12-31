import Foundation

/// 上游 HomeHeaderReturn.kt 的 Swift 对照：首页顶部控件返回落位反馈消费状态。
enum HomeHeaderControl: Equatable { case avatar, search, endAction }
enum HomeSystemWindowMotionPhase: Equatable { case returning, returned, returnCancelled }

final class HomeHeaderReturn {
    let source: HomeHeaderControl
    let landingFromSystemWindow: Bool
    private(set) var systemPhase: HomeSystemWindowMotionPhase?
    private var consumed = false

    init(source: HomeHeaderControl, landingFromSystemWindow: Bool = false) {
        self.source = source
        self.landingFromSystemWindow = landingFromSystemWindow
    }

    func updateSystemPhase(_ phase: HomeSystemWindowMotionPhase) {
        if systemPhase == .returnCancelled && phase == .returned { return }
        systemPhase = phase
    }

    func canLand(navigationRunning: Bool) -> Bool {
        !consumed && !navigationRunning && (!landingFromSystemWindow || systemPhase == .returned)
    }

    func consumeWhenLanded(navigationRunning: Bool) -> Bool {
        guard canLand(navigationRunning: navigationRunning) else { return false }
        if consumed { return false }
        consumed = true
        return true
    }
}