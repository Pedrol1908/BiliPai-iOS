import Foundation

/// 上游 settings/ui/MiuixAboutContent.kt 的 Swift 对照：Miuix 关于页（标题区高度=屏高 52% 钳制 280..520dp、7 秒渐变循环周期与相位）。
let ABOUT_GRADIENT_CYCLE_NANOS: Int64 = 7_000_000_000

func resolveMiuixAboutHeroHeightDp(screenHeightDp: Float) -> Float {
    min(max(screenHeightDp * 0.52, 280), 520)
}

func resolveAboutGradientPhase(elapsedNanos: Int64) -> Float {
    let cycle = Double(ABOUT_GRADIENT_CYCLE_NANOS)
    let phase = Double(elapsedNanos % ABOUT_GRADIENT_CYCLE_NANOS) / cycle
    return Float(min(max(phase, 0), 1))
}

struct MiuixAboutContentSpec: Equatable {
    var heroHeightDp: Float
    var gradientCycleNanos: Int64 = ABOUT_GRADIENT_CYCLE_NANOS
    var showsDevelopersSection: Bool = true
    var showsCommunitySection: Bool = true
}

func resolveMiuixAboutContentSpec(screenHeightDp: Float) -> MiuixAboutContentSpec {
    MiuixAboutContentSpec(heroHeightDp: resolveMiuixAboutHeroHeightDp(screenHeightDp: screenHeightDp))
}