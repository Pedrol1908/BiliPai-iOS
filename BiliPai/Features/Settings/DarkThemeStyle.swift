import Foundation

/// 上游 DarkThemeStyle.kt 的 Swift 对照：深色主题样式。
enum DarkThemeStyle: Int, CaseIterable, Identifiable {
    case standard = 0
    case amoled = 1

    var id: Int { rawValue }

    var label: String {
        switch self {
        case .standard: return "普通黑"
        case .amoled: return "AMOLED纯黑"
        }
    }

    static func fromValue(_ value: Int) -> DarkThemeStyle {
        DarkThemeStyle(rawValue: value) ?? .standard
    }
}
