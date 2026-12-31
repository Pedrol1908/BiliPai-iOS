import Foundation

/// 上游 HomeSelectionIndicatorPolicy.kt 的 Swift 对照：首页选中指示器样式。
enum HomeSelectionIndicatorStyle: Equatable {
    case capsule, md3Underline
}

enum HomeUiStyle: Equatable {
    case material3, miuix
}

enum HomeSelectionIndicatorPolicy {
    static func resolveStyle(uiStyle: HomeUiStyle, liquidGlassEnabled: Bool, forceMaterialUnderline: Bool = false) -> HomeSelectionIndicatorStyle {
        if liquidGlassEnabled { return .capsule }
        if forceMaterialUnderline { return .md3Underline }
        if uiStyle == .miuix { return .capsule }
        return .md3Underline
    }
}
