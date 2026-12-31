import Foundation

/// 上游 halcyon/PlayerPalette.kt 的 Swift 对照：封面/歌词背景共享调色板、种子色生成深浅色方案与颜色明暗/饱和度调整。
struct PlayerPalette: Equatable {
    var top: ProfileChromeColor
    var middle: ProfileChromeColor
    var bottom: ProfileChromeColor
    var accent: ProfileChromeColor
    var onBackground: ProfileChromeColor = .white
    var isLight: Bool = false

    private static let lightContent = ProfileChromeColor(argb: 0xFF16181C)

    static let defaultPalette = PlayerPalette(top: ProfileChromeColor(argb: 0xFF171717), middle: ProfileChromeColor(argb: 0xFF0B0B0D), bottom: .black, accent: ProfileChromeColor(argb: 0xFF2F7DFF))
    static let lightDefault = PlayerPalette(top: ProfileChromeColor(argb: 0xFFFCFCFD), middle: ProfileChromeColor(argb: 0xFFF1F2F5), bottom: ProfileChromeColor(argb: 0xFFE6E8EC), accent: ProfileChromeColor(argb: 0xFF2F7DFF), onBackground: lightContent, isLight: true)

    static func fromSeedColor(seed: ProfileChromeColor, light: Bool = false) -> PlayerPalette {
        let accent = toPlayerAccent(seed)
        if light { return lightPalette(accent) }
        return PlayerPalette(top: accent.darken(0.40), middle: accent.darken(0.66), bottom: accent.darken(0.86), accent: accent)
    }

    static func fromLyricBackgroundSeed(seed: ProfileChromeColor, light: Bool = false) -> PlayerPalette {
        let accent = toPlayerAccent(seed)
        if light { return lightPalette(accent) }
        return PlayerPalette(top: accent.darken(0.42), middle: accent.darken(0.68), bottom: accent.darken(0.88), accent: accent)
    }

    private static func lightPalette(_ accent: ProfileChromeColor) -> PlayerPalette {
        PlayerPalette(top: accent.lighten(0.55), middle: accent.lighten(0.72), bottom: accent.lighten(0.86), accent: accent.darken(0.18), onBackground: lightContent, isLight: true)
    }

    private static func toPlayerAccent(_ color: ProfileChromeColor) -> ProfileChromeColor {
        let r = min(max(Int(color.red * 255), 0), 255)
        let g = min(max(Int(color.green * 255), 0), 255)
        let b = min(max(Int(color.blue * 255), 0), 255)
        var hsv = rgbToHsv(r: r, g: g, b: b)
        if hsv.s < 0.12 { return ProfileChromeColor(argb: 0xFF4D72B8) }
        hsv.s = max(hsv.s, 0.34)
        hsv.v = min(max(hsv.v, 0.46), 0.88)
        let rgb = hsvToRgb(h: hsv.h, s: hsv.s, v: hsv.v)
        return ProfileChromeColor(red: Float(rgb.r) / 255, green: Float(rgb.g) / 255, blue: Float(rgb.b) / 255, alpha: 1)
    }
}

extension ProfileChromeColor {
    func darken(_ amount: Float) -> ProfileChromeColor {
        ProfileChromeColor(red: red * (1 - amount), green: green * (1 - amount), blue: blue * (1 - amount), alpha: 1)
    }

    func lighten(_ amount: Float) -> ProfileChromeColor {
        ProfileChromeColor(red: red + (1 - red) * amount, green: green + (1 - green) * amount, blue: blue + (1 - blue) * amount, alpha: alpha)
    }

    func boosted() -> ProfileChromeColor {
        let maxChannel = max(max(red, green), blue)
        let scale = min(max(0.86 / max(maxChannel, 0.01), 1), 2.4)
        return ProfileChromeColor(red: min(red * scale, 1), green: min(green * scale, 1), blue: min(blue * scale, 1), alpha: 1)
    }
}

private func rgbToHsv(r: Int, g: Int, b: Int) -> (h: Float, s: Float, v: Float) {
    let rf = Float(r) / 255, gf = Float(g) / 255, bf = Float(b) / 255
    let maxV = max(rf, gf, bf), minV = min(rf, gf, bf), delta = maxV - minV
    var h: Float = 0
    if delta > 0 {
        if maxV == rf { h = ((gf - bf) / delta).truncatingRemainder(dividingBy: 6) }
        else if maxV == gf { h = (bf - rf) / delta + 2 }
        else { h = (rf - gf) / delta + 4 }
        h /= 6
        if h < 0 { h += 1 }
    }
    let s = maxV == 0 ? 0 : delta / maxV
    return (h, s, maxV)
}

private func hsvToRgb(h: Float, s: Float, v: Float) -> (r: Int, g: Int, b: Int) {
    let hh = (h.truncatingRemainder(dividingBy: 1) + 1).truncatingRemainder(dividingBy: 1) * 6
    let i = Int(floor(hh))
    let f = hh - Float(i)
    let p = v * (1 - s), q = v * (1 - f * s), t = v * (1 - (1 - f) * s)
    let (r, g, b): (Float, Float, Float)
    switch i % 6 {
    case 0: (r, g, b) = (v, t, p)
    case 1: (r, g, b) = (q, v, p)
    case 2: (r, g, b) = (p, v, t)
    case 3: (r, g, b) = (p, q, v)
    case 4: (r, g, b) = (t, p, v)
    default: (r, g, b) = (v, p, q)
    }
    return (Int((r * 255).rounded()), Int((g * 255).rounded()), Int((b * 255).rounded()))
}