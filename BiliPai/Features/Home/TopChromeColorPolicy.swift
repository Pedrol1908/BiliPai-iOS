import Foundation

/// 上游 home/components/TopChromeColorPolicy.kt 的 Swift 对照：顶部渐隐保留背景色，仅按前景文字对比度做局部保护（45% 背景混合 + 12 次二分回退）。
func resolveTopChromeBaseFill(surfaceColor: AppRGBA, foregroundColor: AppRGBA, backgroundColor: AppRGBA? = nil) -> AppRGBA {
    let surface = surfaceColor.withAlpha(1)
    let sampled = backgroundColor.flatMap { $0.alpha > 0 ? $0 : nil }
    let tinted = sampled.map { AppRGBA.lerp(surface, $0.withAlpha(1), fraction: 0.45) } ?? surface
    func readable(_ color: AppRGBA) -> Bool {
        color.contrastRatio(with: foregroundColor) >= 4.5
    }
    if readable(tinted) { return tinted }
    // 极亮或极暗的取色不能破坏主题原有的文字对比度。
    var low = 0.0
    var high = 1.0
    for _ in 0..<12 {
        let fraction = (low + high) / 2
        if readable(AppRGBA.lerp(tinted, surface, fraction: fraction)) { high = fraction } else { low = fraction }
    }
    return AppRGBA.lerp(tinted, surface, fraction: high)
}

/// protectionAlpha 由壁纸保护层按亮度带/模糊状态解析后传入。
func resolveTopChromeFadeColor(surfaceColor: AppRGBA, foregroundColor: AppRGBA, blurred: Bool, backgroundColor: AppRGBA? = nil, protectionAlpha: Double = 0) -> AppRGBA {
    if surfaceColor.alpha <= 0 { return surfaceColor }
    let fill = resolveTopChromeBaseFill(surfaceColor: surfaceColor, foregroundColor: foregroundColor, backgroundColor: backgroundColor)
    // 有模糊时让真实背景透色；单独渐隐仍保留消隐强度，但不再完全盖实。
    let minimum = blurred ? 0.18 : 0.76
    return fill.withAlpha(max(minimum, protectionAlpha) * surfaceColor.alpha)
}