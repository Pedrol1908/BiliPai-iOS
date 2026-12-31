import Foundation

/// 上游 AppearanceUiPresetDescriptionPolicy.kt 的 Swift 对照：界面风格标题与简介选择。
enum AppearanceUiPresetStyle: Equatable {
    case material3, miuix
}

struct AppearanceUiPresetDescription: Equatable {
    let title: String
    let summary: String
}

enum AppearanceUiPresetDescriptionPolicy {
    static func resolve(selection: AppearanceUiPresetStyle, materialTitle: String, materialSummary: String, miuixTitle: String, miuixSummary: String) -> AppearanceUiPresetDescription {
        switch selection {
        case .material3: return AppearanceUiPresetDescription(title: materialTitle, summary: materialSummary)
        case .miuix: return AppearanceUiPresetDescription(title: miuixTitle, summary: miuixSummary)
        }
    }
}
