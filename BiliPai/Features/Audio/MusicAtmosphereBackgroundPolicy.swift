import Foundation

/// 上游 audio/screen/MusicAtmosphereBackground.kt 的 Swift 对照：音乐氛围背景能量平滑（上升时间常数 400ms、下降 900ms，非有限值归零，防止鼓点/人声瞬态整屏闪烁）。
func resolveMusicAtmosphereEnergy(current: Float, target: Float, elapsedMs: Float) -> Float {
    let from = current.isFinite ? min(max(current, 0), 1) : 0
    let to = target.isFinite ? min(max(target, 0), 1) : 0
    let elapsed = elapsedMs.isFinite ? max(elapsedMs, 0) : 0
    let timeConstant: Float = to > from ? 400 : 900
    if timeConstant <= 0 { return to }
    let delta = elapsed / timeConstant
    let factor = exp(-delta)
    return min(max(to + (from - to) * factor, 0), 1)
}

func resolveMusicAtmosphereTimeConstantMs(rising: Bool) -> Float { rising ? 400 : 900 }

func shouldAnimateMusicAtmosphere(animationGateActive: Bool, playerSurfaceActive: Bool) -> Bool {
    animationGateActive && playerSurfaceActive
}