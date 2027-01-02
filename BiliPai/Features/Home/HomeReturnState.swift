import Foundation

/// 上游 HomeReturnState.kt 的 Swift 对照：首页视口锚点、视频导航代次与返回保护窗消费。
struct HomeReturnStateFeedAnchor: Equatable { let id: String }

final class HomeReturnState {
    var pendingAnchor: HomeReturnStateFeedAnchor?
    private(set) var videoNavigationInProgress = false
    private var navigationGeneration: Int64 = 0
    private var leftHomeDuringVideoNavigation = false
    var contentInteractionRestored: Bool { !videoNavigationInProgress }

    func freezeAnchorIfMissing(_ anchor: HomeReturnStateFeedAnchor) { if pendingAnchor == nil { pendingAnchor = anchor } }

    func beginVideoNavigation(anchor: HomeReturnStateFeedAnchor? = nil) {
        if let anchor { pendingAnchor = anchor }
        navigationGeneration += 1
        leftHomeDuringVideoNavigation = false
        videoNavigationInProgress = true
    }

    func onHomeVisibilityChanged(visible: Bool) {
        if !visible && videoNavigationInProgress { leftHomeDuringVideoNavigation = true }
        else if visible && leftHomeDuringVideoNavigation {
            videoNavigationInProgress = false
            leftHomeDuringVideoNavigation = false
        }
    }

    func finishVideoReturn(protectionDurationMs: Int64, onConsumed: @escaping () -> Void) async -> Bool {
        videoNavigationInProgress = false
        let generation = navigationGeneration
        try? await Task.sleep(nanoseconds: UInt64(max(protectionDurationMs, 0)) * 1_000_000)
        if generation != navigationGeneration || videoNavigationInProgress { return false }
        onConsumed()
        return true
    }

    func consumeAnchor(_ anchor: HomeReturnStateFeedAnchor) { if pendingAnchor == anchor { pendingAnchor = nil } }
}