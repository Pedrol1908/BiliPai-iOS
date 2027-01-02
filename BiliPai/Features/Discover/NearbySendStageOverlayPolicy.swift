import Foundation

/// 上游 nearby/NearbySendStageOverlay.kt 的 Swift 对照：接力发送舞台（0.62 柔和区双曲橡皮筋、甩动/位移触发、210..310ms 惯性收束与 360ms 按钮蓄力、(0.32,0,0.18,1) 抛射曲线与 7% 胶囊吸入回弹）。
let BUTTON_PREP_SPLIT: Float = 0.22

func applyNearbyRubberBandSpec(rawOffsetPx: Float, limitPx: Float) -> Float {
    let maxLimit = abs(limitPx)
    if maxLimit <= 0 { return 0 }
    let absRaw = abs(rawOffsetPx)
    let softZone = maxLimit * 0.62
    if absRaw <= softZone { return rawOffsetPx }
    let excess = absRaw - softZone
    let remaining = maxLimit - softZone
    let damped = softZone + remaining * (1 - 1 / (1 + excess / remaining))
    return rawOffsetPx < 0 ? -damped : damped
}

func shouldTriggerNearbyFlingSendSpec(dragYPx: Float, velocityYPxPerSec: Float, distanceThresholdPx: Float, velocityThresholdPxPerSec: Float, minFlingDistancePx: Float) -> Bool {
    if dragYPx <= -distanceThresholdPx { return true }
    return dragYPx <= -minFlingDistancePx && velocityYPxPerSec <= -velocityThresholdPxPerSec
}

func resolveNearbyLaunchDurationMsSpec(velocityYPxPerSec: Float, fromButton: Bool) -> Int {
    if fromButton { return 360 }
    let speed = min(max(abs(velocityYPxPerSec), 0), 3600)
    let factor = speed / 3600
    return min(max(Int((300 - 90 * factor).rounded()), 210), 310)
}

struct NearbyStageLaunchFrameSpec: Equatable {
    var translationYPx: Float
    var scale: Float
    var alpha: Float
    var rotationXDeg: Float
    var blurFraction: Float
    var scrimAlpha: Float
    var backdropBlurFraction: Float
    var ambientGlowAlpha: Float
    var haloAlpha: Float
    var targetPillImpactScale: Float
}

func resolveNearbyStageLaunchFrameSpec(launchProgress: Float, startY: Float, startScale: Float, targetY: Float, reduceMotion: Bool, startRotationXDeg: Float = 0, fromButton: Bool = false) -> NearbyStageLaunchFrameSpec {
    let p = min(max(launchProgress, 0), 1)
    if reduceMotion {
        return NearbyStageLaunchFrameSpec(translationYPx: 0, scale: 1, alpha: 1 - p, rotationXDeg: 0, blurFraction: 0, scrimAlpha: 0.45 * (1 - p), backdropBlurFraction: 0, ambientGlowAlpha: 0, haloAlpha: 0, targetPillImpactScale: 1)
    }
    let eased: Float
    let flightP: Float
    if fromButton && p <= BUTTON_PREP_SPLIT {
        let t = p / BUTTON_PREP_SPLIT
        let inv = 1 - t
        let lift = 1 - inv * inv * inv
        return NearbyStageLaunchFrameSpec(translationYPx: startY + (-28 - startY) * lift, scale: startScale + 0.035 * lift, alpha: 1, rotationXDeg: startRotationXDeg + 3 * lift, blurFraction: 0, scrimAlpha: 0.54, backdropBlurFraction: 1, ambientGlowAlpha: 0.72 + 0.06 * lift, haloAlpha: 0.28 * lift, targetPillImpactScale: 1)
    }
    if fromButton {
        flightP = min(max((p - BUTTON_PREP_SPLIT) / (1 - BUTTON_PREP_SPLIT), 0), 1)
        eased = buttonLaunchEase(flightP)
    } else {
        flightP = p
        eased = emphasizedEnterEase(p)
    }
    let flightStartY = fromButton ? startY - 28 : startY
    let flightStartScale = fromButton ? startScale + 0.035 : startScale
    let flightStartRot = fromButton ? startRotationXDeg + 3 : startRotationXDeg
    let alpha = min(max(1 - max(flightP - 0.52, 0) / 0.48, 0), 1)
    let impactWindow = min(max((flightP - 0.52) / 0.42, 0), 1)
    let impactScale = 1 - 0.07 * max(sin(Float.pi * impactWindow), 0)
    return NearbyStageLaunchFrameSpec(translationYPx: flightStartY * (1 - eased) + targetY * eased, scale: flightStartScale * (1 - eased) + 0.24 * eased, alpha: alpha, rotationXDeg: flightStartRot * (1 - eased) + 16 * eased, blurFraction: min(max(eased * 0.90, 0), 1), scrimAlpha: 0.54 * (1 - eased), backdropBlurFraction: 1 - eased, ambientGlowAlpha: (fromButton ? 0.78 : 0.72) * (1 - eased), haloAlpha: nearbyFlightEnvelopeSpec(flightP) * 0.88, targetPillImpactScale: impactScale)
}

private func buttonLaunchEase(_ t: Float) -> Float {
    let u = min(max(t, 0), 1)
    let inv = 1 - u
    return 1 - inv * inv * inv * (1 + u * 0.18)
}

private func emphasizedEnterEase(_ t: Float) -> Float {
    let u = min(max(t, 0), 1)
    return u * u * (3 - 2 * u)
}

private func nearbyFlightEnvelopeSpec(_ p: Float) -> Float {
    let u = min(max(p, 0), 1)
    return sin(Float.pi * u)
}