import Foundation

/// 上游 AnimationSettingsPolicy.kt 的 Swift 对照：液态玻璃预览模式文案与强度标签。
struct LiquidGlassPreviewUiState: Equatable {
    let modeLabel: String
    let subtitle: String
    let normalizedProgress: Float
    let strengthLabel: String
}

enum AnimationSettingsPolicy {
    static func resolveLiquidGlassPreviewUiState(progress: Float) -> LiquidGlassPreviewUiState {
        let normalized = progress.isFinite ? min(max(progress, 0), 1) : 0
        let modeLabel: String; let subtitle: String
        if normalized < 0.34 {
            modeLabel = "通透"; subtitle = "更清晰、更通透，折射更明显"
        } else if normalized < 0.68 {
            modeLabel = "柔化"; subtitle = "开始柔化背景，但仍保留液态折射"
        } else {
            modeLabel = "磨砂"; subtitle = "更柔和、更雾化，适合弱化背景干扰"
        }
        return LiquidGlassPreviewUiState(modeLabel: modeLabel, subtitle: subtitle, normalizedProgress: normalized, strengthLabel: "\(Int(normalized * 100))%")
    }
}