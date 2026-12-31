import Foundation

/// 上游 HomeVisualPalette.kt 的 Swift 对照：首页玻璃光谱/竖屏强调色/深浅色底栏与搜索框配色。
enum HomeVisualPalette {
    static let glassSpectrum: [ProfileChromeColor] = [
        ProfileChromeColor(argb: 0xFFFF6B6B),
        ProfileChromeColor(argb: 0xFFFF8E53),
        ProfileChromeColor(argb: 0xFFFFD93D),
        ProfileChromeColor(argb: 0xFF6BCB77),
        ProfileChromeColor(argb: 0xFF4D96FF),
        ProfileChromeColor(argb: 0xFF9B59B6),
        ProfileChromeColor(argb: 0xFFFF6B6B),
    ]
    static let verticalVideoAccent = ProfileChromeColor(argb: 0xFF00D1B2)
    static let iosDarkChrome = ProfileChromeColor(argb: 0xFF111820)
    static let bottomBarIceLight = ProfileChromeColor(argb: 0xFFEAF8FF)
    static let bottomBarIce = ProfileChromeColor(argb: 0xFFDFF5FF)
    static let searchFieldDark = ProfileChromeColor(argb: 0xFFE1E8E5)
    static let searchFieldLight = ProfileChromeColor(argb: 0xFFEAF2EF)
    static let biliPaiDarkSurface = ProfileChromeColor(argb: 0xFF242424)
}