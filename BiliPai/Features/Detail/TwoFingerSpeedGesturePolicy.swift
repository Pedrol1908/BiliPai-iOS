import Foundation

/// 上游 TwoFingerSpeedGesturePolicy.kt 的 Swift 对照：双指速度手势开关、轴向锁定与档位计算。
struct TwoFingerSpeedToggleState: Equatable { var verticalEnabled: Bool = false; var horizontalEnabled: Bool = false }
enum TwoFingerSpeedGestureMode: Equatable { case off, vertical, horizontal }
enum LockedTwoFingerSpeedAxis: Equatable { case vertical, horizontal }

enum TwoFingerSpeedGesturePolicy {
    static func applyVerticalToggle(current: TwoFingerSpeedToggleState, enabled: Bool) -> TwoFingerSpeedToggleState {
        if enabled { return TwoFingerSpeedToggleState(verticalEnabled: true, horizontalEnabled: false) }
        var copy = current; copy.verticalEnabled = false; return copy
    }

    static func applyHorizontalToggle(current: TwoFingerSpeedToggleState, enabled: Bool) -> TwoFingerSpeedToggleState {
        if enabled { return TwoFingerSpeedToggleState(verticalEnabled: false, horizontalEnabled: true) }
        var copy = current; copy.horizontalEnabled = false; return copy
    }

    static func resolveMode(verticalEnabled: Bool, horizontalEnabled: Bool) -> TwoFingerSpeedGestureMode {
        if verticalEnabled { return .vertical }
        if horizontalEnabled { return .horizontal }
        return .off
    }

    static func resolveLockedAxis(mode: TwoFingerSpeedGestureMode, totalDragX: Float, totalDragY: Float, thresholdPx: Float) -> LockedTwoFingerSpeedAxis? {
        switch mode {
        case .vertical: return abs(totalDragY) >= thresholdPx && abs(totalDragY) > abs(totalDragX) ? .vertical : nil
        case .horizontal: return abs(totalDragX) >= thresholdPx && abs(totalDragX) > abs(totalDragY) ? .horizontal : nil
        case .off: return nil
        }
    }

    static func resolvePlaybackSpeed(startSpeed: Float, mode: TwoFingerSpeedGestureMode, totalDragX: Float, totalDragY: Float, containerWidthPx: Float, containerHeightPx: Float, supportedSpeeds: [Float]) -> Float {
        if mode == .off || supportedSpeeds.isEmpty { return startSpeed }
        let snappedStart = supportedSpeeds.min(by: { abs($0 - startSpeed) < abs($1 - startSpeed) }) ?? startSpeed
        let startIndex = max(supportedSpeeds.firstIndex(of: snappedStart) ?? 0, 0)
        let primaryDrag: Float
        switch mode { case .vertical: primaryDrag = -totalDragY; case .horizontal: primaryDrag = totalDragX; case .off: primaryDrag = 0 }
        let containerSize: Float
        switch mode { case .vertical: containerSize = containerHeightPx; case .horizontal: containerSize = containerWidthPx; case .off: containerSize = 0 }
        let safeContainer = max(containerSize, 1)
        let stepPx = max(safeContainer * 0.12, 72)
        let stepOffset = Int(primaryDrag / stepPx)
        let targetIndex = min(max(startIndex + stepOffset, 0), supportedSpeeds.count - 1)
        return supportedSpeeds[targetIndex]
    }
}