import Foundation

/// 上游 AppThemeMode.kt 的 Swift 对照：主题模式枚举。
enum AppThemeMode: Int, CaseIterable, Identifiable {
    case followSystem = 0
    case light = 1
    case dark = 2

    var id: Int { rawValue }

    var label: String {
        switch self {
        case .followSystem: return "跟随系统"
        case .light: return "浅色模式"
        case .dark: return "深色模式"
        }
    }

    var storageValue: String {
        switch self {
        case .followSystem: return "system"
        case .light: return "light"
        case .dark: return "dark"
        }
    }

    static func fromValue(_ value: Int) -> AppThemeMode {
        AppThemeMode(rawValue: value) ?? .followSystem
    }

    static func fromStorageValue(_ value: String) -> AppThemeMode {
        switch value {
        case "light": return .light
        case "dark": return .dark
        default: return .followSystem
        }
    }
}
