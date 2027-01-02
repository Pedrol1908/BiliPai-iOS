import Foundation

/// 上游 home/components/cards/WallpaperCardTonePolicy.kt 的 Swift 对照：保留壁纸色相/限制色度/对比度回退的卡片衬色与中性毛玻璃衬色（Swift 侧用 AppRGBA 近似 HCT）。
struct WallpaperBackdropColorBounds: Equatable {
    var lower: AppRGBA
    var upper: AppRGBA
}

private let wallpaperToneCacheMaxEntries = 16

private struct NeutralFrostedToneKey: Equatable {
    var defaultContainerHex: String
    var titleHex: String
    var subtitleHex: String
    var lowerHex: String
    var upperHex: String
}

private final class WallpaperToneCache {
    private var entries: [NeutralFrostedToneKey: AppRGBA] = [:]
    private var order: [NeutralFrostedToneKey] = []
    func get(_ key: NeutralFrostedToneKey) -> AppRGBA? {
        guard let value = entries[key] else { return nil }
        if let index = order.firstIndex(of: key) { order.remove(at: index); order.append(key) }
        return value
    }
    func put(_ key: NeutralFrostedToneKey, _ value: AppRGBA) {
        entries[key] = value
        if let index = order.firstIndex(of: key) { order.remove(at: index) }
        order.append(key)
        while entries.count > wallpaperToneCacheMaxEntries, let oldest = order.first { order.removeFirst(); entries.removeValue(forKey: oldest) }
    }
}

private let wallpaperToneCache = WallpaperToneCache()

private func compositeOver(_ top: AppRGBA, _ bottom: AppRGBA) -> AppRGBA {
    let a = min(max(top.alpha, 0), 1)
    let b = min(max(bottom.alpha, 0), 1)
    let outAlpha = a + b * (1 - a)
    if outAlpha <= 0 { return AppRGBA(red: 0, green: 0, blue: 0, alpha: 0) }
    return AppRGBA(
        red: (top.red * a + bottom.red * b * (1 - a)) / outAlpha,
        green: (top.green * a + bottom.green * b * (1 - a)) / outAlpha,
        blue: (top.blue * a + bottom.blue * b * (1 - a)) / outAlpha,
        alpha: outAlpha
    )
}

private func toneClampedColor(_ source: AppRGBA, targetLuminance: Double) -> AppRGBA {
    let base = source.withAlpha(1)
    var lum = base.luminance
    if abs(lum - targetLuminance) < 0.001 { return base }
    // 保持 RGB 相对关系，用明度目标向黑/白等比靠拢，近似 HCT 的色相保持。
    if targetLuminance > lum {
        let white = AppRGBA.white
        var low = 0.0, high = 1.0
        for _ in 0..<12 {
            let mid = (low + high) / 2
            let candidate = AppRGBA.lerp(base, white, fraction: mid)
            if candidate.luminance < targetLuminance { low = mid } else { high = mid }
        }
        return AppRGBA.lerp(base, white, fraction: high)
    } else {
        let black = AppRGBA.black
        var low = 0.0, high = 1.0
        for _ in 0..<12 {
            let mid = (low + high) / 2
            let candidate = AppRGBA.lerp(base, black, fraction: mid)
            if candidate.luminance > targetLuminance { low = mid } else { high = mid }
        }
        return AppRGBA.lerp(base, black, fraction: high)
    }
}

/// 保留壁纸色相，限制色度，并为当前主题的标题、元数据留出可读明度。
func resolveWallpaperCardTint(wallpaperColor: AppRGBA, defaultContainerColor: AppRGBA, frostedGlassEnabled: Bool, isDataSaverActive: Bool = false, titleColor: AppRGBA? = nil, subtitleColor: AppRGBA? = nil, maxChroma: Double = .infinity, backdropColorBounds: WallpaperBackdropColorBounds? = nil) -> AppRGBA {
    let dark = defaultContainerColor.luminance < 0.5
    let resolvedTitle = titleColor ?? (dark ? AppRGBA.white : AppRGBA.black)
    let resolvedSubtitle = subtitleColor ?? (dark ? AppRGBA(hex: 0xCAC4D0) : AppRGBA(hex: 0x49454F))
    let desiredTone = dark ? (frostedGlassEnabled ? 0.14 : 0.20) : (frostedGlassEnabled ? 0.88 : 0.84)
    let source = wallpaperColor.withAlpha(1)
    // 色度上限近似：限制原色与灰度之间的差异幅度。
    let grey = AppRGBA(red: source.luminance, green: source.luminance, blue: source.luminance)
    let desaturation: Double = {
        let cap = min(maxChroma, frostedGlassEnabled ? (dark ? 12 : 28) : (dark ? 16 : 36))
        if cap <= 0 { return 0 }
        if cap.isInfinite { return 0 }
        return min(max(1 - cap / 100, 0), 0.85)
    }()
    let base = AppRGBA.lerp(source, grey, fraction: desaturation)
    var toned = toneClampedColor(base, targetLuminance: desiredTone)
    let minimumContrast = 4.5 + 0.1
    func readable(_ background: AppRGBA) -> Bool {
        compositeOver(resolvedTitle, background).contrastRatio(with: background) >= minimumContrast && compositeOver(resolvedSubtitle, background).contrastRatio(with: background) >= minimumContrast
    }
    if !readable(toned) {
        let passingTone = dark ? 0.0 : 1.0
        var passing = toneClampedColor(base, targetLuminance: passingTone)
        var failingTone = desiredTone
        var passingValue = passingTone
        for _ in 0..<8 {
            let tone = (failingTone + passingValue) / 2
            let candidate = toneClampedColor(base, targetLuminance: tone)
            if readable(candidate) { passing = candidate; passingValue = tone } else { failingTone = tone }
        }
        toned = passing
    }
    if !frostedGlassEnabled { return toned }
    let lower = backdropColorBounds?.lower ?? AppRGBA.black
    let upper = backdropColorBounds?.upper ?? AppRGBA.white
    func readableAt(_ alpha: Double) -> Bool {
        let plate = toned.withAlpha(alpha)
        return readable(compositeOver(plate, lower)) && readable(compositeOver(plate, upper))
    }
    var minimumAlpha: Double
    if backdropColorBounds != nil { minimumAlpha = dark ? 0.36 : 0.24 }
    else if isDataSaverActive { minimumAlpha = 0.76 }
    else { minimumAlpha = dark ? 0.44 : 0.36 }
    if readableAt(minimumAlpha) { return toned.withAlpha(minimumAlpha) }
    var failingAlpha = minimumAlpha
    var passingAlpha = 1.0
    for _ in 0..<10 {
        let alpha = (failingAlpha + passingAlpha) / 2
        if readableAt(alpha) { passingAlpha = alpha } else { failingAlpha = alpha }
    }
    return toned.withAlpha(passingAlpha)
}

/// 固定模式只从当前主题选择衬色，底图亮度用于维持文字对比度。
func resolveNeutralFrostedCardTint(defaultContainerColor: AppRGBA, titleColor: AppRGBA, subtitleColor: AppRGBA, backdropColorBounds: WallpaperBackdropColorBounds? = nil) -> AppRGBA {
    let key = NeutralFrostedToneKey(defaultContainerHex: "\(defaultContainerColor.red),\(defaultContainerColor.green),\(defaultContainerColor.blue)", titleHex: "\(titleColor.red),\(titleColor.green),\(titleColor.blue)", subtitleHex: "\(subtitleColor.red),\(subtitleColor.green),\(subtitleColor.blue)", lowerHex: backdropColorBounds.map { "\($0.lower.red),\($0.lower.green),\($0.lower.blue)" } ?? "", upperHex: backdropColorBounds.map { "\($0.upper.red),\($0.upper.green),\($0.upper.blue)" } ?? "")
    if let cached = wallpaperToneCache.get(key) { return cached }
    let computed = resolveWallpaperCardTint(wallpaperColor: defaultContainerColor, defaultContainerColor: defaultContainerColor, frostedGlassEnabled: true, titleColor: titleColor, subtitleColor: subtitleColor, maxChroma: 4, backdropColorBounds: backdropColorBounds)
    wallpaperToneCache.put(key, computed)
    return computed
}

/// 保留封面色相，限制信息区色度，并为主题文字保留对比度。
func resolveCoverCardTint(coverColor: AppRGBA, defaultContainerColor: AppRGBA, titleColor: AppRGBA, subtitleColor: AppRGBA, blurredCover: Bool = false) -> AppRGBA {
    let dark = defaultContainerColor.luminance < 0.5
    return resolveWallpaperCardTint(wallpaperColor: coverColor, defaultContainerColor: defaultContainerColor, frostedGlassEnabled: blurredCover, titleColor: titleColor, subtitleColor: subtitleColor, maxChroma: dark ? 10 : 18)
}

/// 由壁纸取色生成卡片表面调色板（5 个色点 + 可读性亮度带近似）。
func resolveWallpaperCardSurfacePalette(wallpaperPalette: WallpaperPalette, defaultContainerColor: AppRGBA, titleColor: AppRGBA, subtitleColor: AppRGBA, frostedGlassEnabled: Bool, isDataSaverActive: Bool = false, backdropColorBounds: WallpaperBackdropColorBounds? = nil) -> WallpaperPalette {
    let stops = wallpaperPalette.stops.isEmpty ? [wallpaperPalette.topColor, wallpaperPalette.bottomColor] : wallpaperPalette.stops
    let tonedStops = stops.map { stop in
        resolveWallpaperCardTint(wallpaperColor: stop, defaultContainerColor: defaultContainerColor, frostedGlassEnabled: frostedGlassEnabled, isDataSaverActive: isDataSaverActive, titleColor: titleColor, subtitleColor: subtitleColor, backdropColorBounds: backdropColorBounds)
    }
    return WallpaperPalette(topColor: tonedStops.first ?? defaultContainerColor, bottomColor: tonedStops.last ?? defaultContainerColor, dominantColor: tonedStops[tonedStops.count / 2], stops: tonedStops, readability: wallpaperPalette.readability)
}