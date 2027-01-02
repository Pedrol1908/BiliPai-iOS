import Foundation

/// 上游 video/ui/overlay/MiniPlayerOverlayPositionPolicy.kt 的 Swift 对照：迷你播放器边界钳制、铰链安全区、尺寸变更、甩动藏边与松手落点。
struct MiniPlayerOverlayOffset: Equatable {
    var x: Float
    var y: Float
}

struct MiniPlayerResizeBounds: Equatable {
    var minWidthDp: Float
    var maxWidthDp: Float
}

struct MiniPlayerHingeRect: Equatable {
    var left: Int
    var top: Int
    var right: Int
    var bottom: Int
    var width: Int { right - left }
    var height: Int { bottom - top }
}

func clampMiniPlayerOverlayOffset(offsetX: Float, offsetY: Float, screenWidthPx: Float, screenHeightPx: Float, miniPlayerWidthPx: Float, miniPlayerHeightPx: Float, outerPaddingPx: Float, topInsetPx: Float, bottomInsetPx: Float, hingeSafeRegions: [MiniPlayerHingeRect] = []) -> MiniPlayerOverlayOffset {
    let minX = outerPaddingPx
    let maxX = max(screenWidthPx - miniPlayerWidthPx - outerPaddingPx, minX)
    let minY = outerPaddingPx + topInsetPx
    let maxY = max(screenHeightPx - miniPlayerHeightPx - outerPaddingPx - bottomInsetPx, minY)
    let baseX = min(max(offsetX, minX), maxX)
    let baseY = min(max(offsetY, minY), maxY)
    if hingeSafeRegions.count <= 1 { return MiniPlayerOverlayOffset(x: baseX, y: baseY) }
    let targetCenterX = baseX + miniPlayerWidthPx * 0.5
    let targetCenterY = baseY + miniPlayerHeightPx * 0.5
    let fittingRegions = hingeSafeRegions.filter { Float($0.width) >= miniPlayerWidthPx && Float($0.height) >= miniPlayerHeightPx }
    let candidates = fittingRegions.isEmpty ? hingeSafeRegions : fittingRegions
    func regionBounds(_ region: MiniPlayerHingeRect) -> (minX: Float, maxX: Float, minY: Float, maxY: Float) {
        let rMinX = max(minX, Float(region.left) + outerPaddingPx)
        let rMaxX = max(min(maxX, Float(region.right) - miniPlayerWidthPx - outerPaddingPx), rMinX)
        let rMinY = max(minY, Float(region.top) + outerPaddingPx)
        let rMaxY = max(min(maxY, Float(region.bottom) - miniPlayerHeightPx - outerPaddingPx), rMinY)
        return (rMinX, rMaxX, rMinY, rMaxY)
    }
    var chosen: MiniPlayerHingeRect? = nil
    var chosenDistance = Float.infinity
    for region in candidates {
        let b = regionBounds(region)
        let cx = min(max(baseX, b.minX), b.maxX) + miniPlayerWidthPx * 0.5
        let cy = min(max(baseY, b.minY), b.maxY) + miniPlayerHeightPx * 0.5
        let dx = cx - targetCenterX, dy = cy - targetCenterY
        let distance = dx * dx + dy * dy
        if distance < chosenDistance { chosenDistance = distance; chosen = region }
    }
    guard let region = chosen else { return MiniPlayerOverlayOffset(x: baseX, y: baseY) }
    let b = regionBounds(region)
    return MiniPlayerOverlayOffset(x: min(max(baseX, b.minX), b.maxX), y: min(max(baseY, b.minY), b.maxY))
}

func resolveMiniPlayerInitialOverlayOffset(cardLeftPx: Float?, entryFromLeft: Bool, screenWidthPx: Float, screenHeightPx: Float, miniPlayerWidthPx: Float, miniPlayerHeightPx: Float, outerPaddingPx: Float, topInsetPx: Float, bottomInsetPx: Float, hingeSafeRegions: [MiniPlayerHingeRect] = []) -> MiniPlayerOverlayOffset {
    let x = cardLeftPx ?? (entryFromLeft ? outerPaddingPx : screenWidthPx - miniPlayerWidthPx - outerPaddingPx)
    let y = resolveMiniPlayerDockedBottomOffsetY(screenHeightPx: screenHeightPx, miniPlayerHeightPx: miniPlayerHeightPx, outerPaddingPx: outerPaddingPx, bottomInsetPx: bottomInsetPx)
    return clampMiniPlayerOverlayOffset(offsetX: x, offsetY: y, screenWidthPx: screenWidthPx, screenHeightPx: screenHeightPx, miniPlayerWidthPx: miniPlayerWidthPx, miniPlayerHeightPx: miniPlayerHeightPx, outerPaddingPx: outerPaddingPx, topInsetPx: topInsetPx, bottomInsetPx: bottomInsetPx, hingeSafeRegions: hingeSafeRegions)
}

func resolveMiniPlayerOffsetAfterSizeChanged(offsetX: Float, offsetY: Float, screenWidthPx: Float, screenHeightPx: Float, miniPlayerWidthPx: Float, miniPlayerHeightPx: Float, outerPaddingPx: Float, topInsetPx: Float, bottomInsetPx: Float, hingeSafeRegions: [MiniPlayerHingeRect] = []) -> MiniPlayerOverlayOffset {
    clampMiniPlayerOverlayOffset(offsetX: offsetX, offsetY: offsetY, screenWidthPx: screenWidthPx, screenHeightPx: screenHeightPx, miniPlayerWidthPx: miniPlayerWidthPx, miniPlayerHeightPx: miniPlayerHeightPx, outerPaddingPx: outerPaddingPx, topInsetPx: topInsetPx, bottomInsetPx: bottomInsetPx, hingeSafeRegions: hingeSafeRegions)
}

func resolveMiniPlayerDockedBottomOffsetY(screenHeightPx: Float, miniPlayerHeightPx: Float, outerPaddingPx: Float, bottomInsetPx: Float) -> Float {
    screenHeightPx - miniPlayerHeightPx - outerPaddingPx - bottomInsetPx
}

func resolveMiniPlayerResizeBounds(defaultWidthDp: Int, defaultHeightDp: Int, screenWidthDp: Int, screenHeightDp: Int, outerPaddingDp: Int, topInsetDp: Int, bottomInsetDp: Int, videoAspectRatio: Float? = nil) -> MiniPlayerResizeBounds {
    let availableWidth = Float(max(screenWidthDp - outerPaddingDp * 2, 1))
    let availableHeight = Float(max(screenHeightDp - outerPaddingDp * 2 - topInsetDp - bottomInsetDp, 1))
    let ratio = videoAspectRatio ?? Float(defaultWidthDp) / Float(max(defaultHeightDp, 1))
    let reference = MiniPlayerOverlayLayoutPolicyResolver.resolveAdaptiveMiniPlayerDimensions(videoAspectRatio: ratio, currentWidthDp: Float(defaultWidthDp), defaultHeightDp: Float(defaultHeightDp))
    let maxScale = min(1.75, min(availableWidth / max(reference.widthDp, 1), availableHeight / max(reference.heightDp, 1)))
    let maxWidth = max(Float(defaultWidthDp) * maxScale, 1)
    return MiniPlayerResizeBounds(minWidthDp: min(max(Float(defaultWidthDp) * 0.75, 168), maxWidth), maxWidthDp: maxWidth)
}

enum MiniPlayerEdgeStashSide: Equatable { case left, right }
let MINI_PLAYER_FLING_PROJECTION_SECONDS: Float = 0.22
let MINI_PLAYER_MAX_RELEASE_VELOCITY_PX_PER_SEC: Float = 4200
let MINI_PLAYER_FLING_STASH_VELOCITY_DP_PER_SEC: Float = 1350
private let miniPlayerFlingStashEdgeProximityMultiplier: Float = 1.5
private let miniPlayerFlingStashHorizontalDominance: Float = 1.25

struct MiniPlayerReleaseDecision: Equatable {
    var targetX: Float
    var targetY: Float
    var initialVelocityX: Float
    var initialVelocityY: Float
    var stashSide: MiniPlayerEdgeStashSide?
}

/// Ordinary edge docking never arms hiding. Pull outward; a smaller release threshold avoids flicker.
func resolveMiniPlayerEdgeStashSide(rawOffsetX: Float, minOffsetX: Float, maxOffsetX: Float, thresholdPx: Float, previousSide: MiniPlayerEdgeStashSide? = nil) -> MiniPlayerEdgeStashSide? {
    if !rawOffsetX.isFinite || !minOffsetX.isFinite || !maxOffsetX.isFinite || !thresholdPx.isFinite || thresholdPx <= 0 || maxOffsetX < minOffsetX { return nil }
    let leftThreshold = thresholdPx * (previousSide == .left ? 0.65 : 1)
    let rightThreshold = thresholdPx * (previousSide == .right ? 0.65 : 1)
    if minOffsetX - rawOffsetX >= leftThreshold { return .left }
    if rawOffsetX - maxOffsetX >= rightThreshold { return .right }
    return nil
}

private func sanitizeMiniPlayerSpringVelocity(current: Float, target: Float, velocity: Float, minBound: Float, maxBound: Float) -> Float {
    if velocity == 0 { return 0 }
    let delta = target - current
    if abs(delta) < 1 {
        let pushingPastWall = (target <= minBound + 1 && velocity < 0) || (target >= maxBound - 1 && velocity > 0)
        return pushingPastWall ? 0 : velocity
    }
    return delta * velocity < 0 ? 0 : velocity
}

/// 2D 惯性落点投影 + 快甩藏边决策。
func resolveMiniPlayerReleaseTarget(offsetX: Float, offsetY: Float, velocityXPxPerSec: Float, velocityYPxPerSec: Float, screenWidthPx: Float, screenHeightPx: Float, miniPlayerWidthPx: Float, miniPlayerHeightPx: Float, outerPaddingPx: Float, topInsetPx: Float, bottomInsetPx: Float, edgeStashThresholdPx: Float, flingStashVelocityPxPerSec: Float, currentEdgeStashSide: MiniPlayerEdgeStashSide? = nil, hingeSafeRegions: [MiniPlayerHingeRect] = []) -> MiniPlayerReleaseDecision {
    let safeX = offsetX.isFinite ? offsetX : outerPaddingPx
    let safeY = offsetY.isFinite ? offsetY : outerPaddingPx + topInsetPx
    if let side = currentEdgeStashSide {
        return MiniPlayerReleaseDecision(targetX: safeX, targetY: safeY, initialVelocityX: 0, initialVelocityY: 0, stashSide: side)
    }
    let vx = velocityXPxPerSec.isFinite ? min(max(velocityXPxPerSec, -MINI_PLAYER_MAX_RELEASE_VELOCITY_PX_PER_SEC), MINI_PLAYER_MAX_RELEASE_VELOCITY_PX_PER_SEC) : 0
    let vy = velocityYPxPerSec.isFinite ? min(max(velocityYPxPerSec, -MINI_PLAYER_MAX_RELEASE_VELOCITY_PX_PER_SEC), MINI_PLAYER_MAX_RELEASE_VELOCITY_PX_PER_SEC) : 0
    let minX = outerPaddingPx
    let maxX = max(screenWidthPx - miniPlayerWidthPx - outerPaddingPx, minX)
    let minY = outerPaddingPx + topInsetPx
    let maxY = max(screenHeightPx - miniPlayerHeightPx - outerPaddingPx - bottomInsetPx, minY)
    if flingStashVelocityPxPerSec.isFinite && flingStashVelocityPxPerSec > 0 && edgeStashThresholdPx.isFinite && edgeStashThresholdPx > 0 {
        let edgeProximity = edgeStashThresholdPx * miniPlayerFlingStashEdgeProximityMultiplier
        let horizontalDominant = abs(vx) >= abs(vy) * miniPlayerFlingStashHorizontalDominance
        if horizontalDominant {
            if safeX <= minX + edgeProximity && vx <= -flingStashVelocityPxPerSec {
                return MiniPlayerReleaseDecision(targetX: safeX, targetY: safeY, initialVelocityX: 0, initialVelocityY: 0, stashSide: .left)
            }
            if safeX >= maxX - edgeProximity && vx >= flingStashVelocityPxPerSec {
                return MiniPlayerReleaseDecision(targetX: safeX, targetY: safeY, initialVelocityX: 0, initialVelocityY: 0, stashSide: .right)
            }
        }
    }
    let projectedCenterX = safeX + miniPlayerWidthPx * 0.5 + vx * MINI_PLAYER_FLING_PROJECTION_SECONDS
    let rawTargetX = projectedCenterX < screenWidthPx * 0.5 ? minX : maxX
    let rawTargetY = safeY + vy * MINI_PLAYER_FLING_PROJECTION_SECONDS
    let clamped = clampMiniPlayerOverlayOffset(offsetX: rawTargetX, offsetY: rawTargetY, screenWidthPx: screenWidthPx, screenHeightPx: screenHeightPx, miniPlayerWidthPx: miniPlayerWidthPx, miniPlayerHeightPx: miniPlayerHeightPx, outerPaddingPx: outerPaddingPx, topInsetPx: topInsetPx, bottomInsetPx: bottomInsetPx, hingeSafeRegions: hingeSafeRegions)
    let effectiveVx = sanitizeMiniPlayerSpringVelocity(current: safeX, target: clamped.x, velocity: vx, minBound: minX, maxBound: maxX)
    let effectiveVy = sanitizeMiniPlayerSpringVelocity(current: safeY, target: clamped.y, velocity: vy, minBound: minY, maxBound: maxY)
    return MiniPlayerReleaseDecision(targetX: clamped.x, targetY: clamped.y, initialVelocityX: effectiveVx, initialVelocityY: effectiveVy, stashSide: nil)
}