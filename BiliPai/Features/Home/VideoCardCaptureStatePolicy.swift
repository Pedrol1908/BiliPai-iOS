import Foundation

/// 上游 home/components/cards/VideoCardCaptureState.kt 的 Swift 对照：卡片与封面绘制完成记录、点击冻结所有权与进场后像素捕获门控。
struct VideoCardCaptureState: Equatable {
    private(set) var frozen: Bool = false
    private(set) var cardRecorded: Bool = false
    private(set) var coverRecorded: Bool = false

    var sourceRecorded: Bool { cardRecorded && coverRecorded }

    mutating func onCardRecorded() { cardRecorded = true }
    mutating func onCoverRecorded() { coverRecorded = true }
    mutating func freezeOnClick() { frozen = true }

    func freezeCard(isCurrentOwner: Bool) -> Bool { frozen && isCurrentOwner }
    func freezeCover(isCurrentOwner: Bool) -> Bool { frozen && isCurrentOwner }
}

/// 进场后捕获条件：卡片层未释放、仍为活跃像素所有者与当前层所有者、允许捕获、条目工作未释放、处于 IDLE 且无返回手势/恢复手势。
func shouldCaptureVideoCardPixelsAfterEntry(phase: VideoCardTransitionBackgroundPhase, isReturnGestureInProgress: Bool, isGestureRestoreInProgress: Bool, cardLayerReleased: Bool, isActivePixelOwner: Bool, isCurrentLayerOwner: Bool, captureAllowed: Bool, entryWorkReleased: Bool) -> Bool {
    if cardLayerReleased || !isActivePixelOwner || !isCurrentLayerOwner || !captureAllowed || entryWorkReleased { return false }
    return phase == .idle && !isReturnGestureInProgress && !isGestureRestoreInProgress
}