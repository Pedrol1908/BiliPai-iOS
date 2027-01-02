import Foundation

/// 上游 settings/AppearanceThemeSegmentPolicy.kt 的 Swift 对照：主题模式/种子色板样式选项与文案说明。
enum AppThemeModeOption: String, CaseIterable, Equatable {
    case followSystem = "FOLLOW_SYSTEM", light = "LIGHT", dark = "DARK"

    var label: String {
        switch self { case .followSystem: return "跟随系统"; case .light: return "浅色"; case .dark: return "深色" }
    }
}

enum SeedPaletteStyleSpec: String, CaseIterable, Equatable {
    case standard = "Standard"
    case tonalSpot = "TonalSpot"
    case neutral = "Neutral"
    case vibrant = "Vibrant"
    case expressive = "Expressive"
    case rainbow = "Rainbow"
    case fruitSalad = "FruitSalad"
    case monochrome = "Monochrome"
    case fidelity = "Fidelity"
    case content = "Content"
    case material = "Material"
    case material3Legacy = "Material3Legacy"
    case soft = "Soft"
    case vivid = "Vivid"
    case vividSurfaces = "VividSurfaces"
    case highContrast = "HighContrast"
    case ultraContrast = "UltraContrast"
    case jolly = "Jolly"
    case vividBackground = "VividBackground"
    case oneHue = "OneHue"
    case candyPop = "CandyPop"
    case chroma = "Chroma"

    var label: String {
        switch self {
        case .standard: return "标准"
        case .tonalSpot: return "柔和"
        case .neutral: return "中性"
        case .vibrant: return "鲜艳"
        case .expressive: return "表现力"
        case .rainbow: return "彩虹"
        case .fruitSalad: return "水果沙拉"
        case .monochrome: return "单色"
        case .fidelity: return "高保真"
        case .content: return "内容"
        case .material: return "Material"
        case .material3Legacy: return "Material 3 经典"
        case .soft: return "柔和氛围"
        case .vivid: return "浓郁"
        case .vividSurfaces: return "鲜艳表面"
        case .highContrast: return "高对比度"
        case .ultraContrast: return "超高对比度"
        case .jolly: return "欢快"
        case .vividBackground: return "鲜艳背景"
        case .oneHue: return "单色相"
        case .candyPop: return "糖果波普"
        case .chroma: return "彩度"
        }
    }
}

struct ThemeSegmentOption<T: Equatable>: Equatable {
    var value: T
    var label: String
    var description: String? = nil
}

func resolveThemeModeSegmentOptions(followSystemLabel: String = "跟随系统", lightLabel: String = "浅色", darkLabel: String = "深色") -> [ThemeSegmentOption<AppThemeModeOption>] {
    [ThemeSegmentOption(value: .followSystem, label: followSystemLabel), ThemeSegmentOption(value: .light, label: lightLabel), ThemeSegmentOption(value: .dark, label: darkLabel)]
}

func resolveSeedPaletteStyleDescription(_ style: SeedPaletteStyleSpec) -> String {
    switch style {
    case .standard: return "自由搭配下方的色彩风格与对比度"
    case .tonalSpot: return "柔和自然的默认配色，适合日常使用"
    case .neutral: return "以灰色为主，带一点主题色，简洁低调"
    case .vibrant: return "让主题色更鲜艳，搭配丰富的辅助颜色"
    case .expressive: return "大胆尝试不同颜色，带来更活泼的搭配"
    case .rainbow: return "保留你选的颜色，搭配简洁的灰色背景"
    case .fruitSalad: return "加入清新明亮的配色，保留部分原有颜色"
    case .monochrome: return "只使用黑、白、灰，呈现纯粹的简约风格"
    case .fidelity: return "尽量保留你选的颜色，搭配反差鲜明的辅助色"
    case .content: return "围绕你选的颜色，搭配接近的辅助色"
    case .material: return "柔和耐看的经典 Material 配色"
    case .material3Legacy: return "经典 Material 配色，主题色鲜明、背景更素净"
    case .soft: return "让各处颜色更柔和，减少鲜艳感"
    case .vivid: return "让你选的主题色更浓郁、更醒目"
    case .vividSurfaces: return "主题色更醒目，背景和卡片也带有更多颜色"
    case .highContrast: return "让文字、按钮和背景更容易区分"
    case .ultraContrast: return "进一步拉开明暗差别，让内容更醒目"
    case .jolly: return "鲜艳明快的颜色搭配，整体更活泼"
    case .vividBackground: return "背景也带有主题色，浅色更明亮、深色更深沉"
    case .oneHue: return "围绕同一种颜色，用深浅变化区分按钮和卡片"
    case .candyPop: return "明亮鲜艳的糖果配色，文字会自动调整以便阅读"
    case .chroma: return "保留你选的颜色的鲜艳程度，突出原有特色"
    }
}

private let materialSeedPaletteOrder: [SeedPaletteStyleSpec] = [.standard, .tonalSpot, .neutral, .vibrant, .expressive, .rainbow, .fruitSalad, .monochrome, .fidelity, .content]

func resolveSeedPaletteStyleOptions() -> [ThemeSegmentOption<SeedPaletteStyleSpec>] {
    let material = materialSeedPaletteOrder
    let extras = SeedPaletteStyleSpec.allCases.filter { !material.contains($0) }
    return (material + extras).map { ThemeSegmentOption(value: $0, label: $0.label, description: resolveSeedPaletteStyleDescription($0)) }
}

func resolveSeedPaletteStyleIndex(_ style: SeedPaletteStyleSpec) -> Int {
    resolveSeedPaletteStyleOptions().firstIndex { $0.value == style } ?? 0
}