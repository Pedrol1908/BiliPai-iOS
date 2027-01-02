import Foundation

/// 上游 video/ui/components/GlassComponents.kt 的 Swift 对照：玻璃封面时长标签与首页阴影文字样式一致，不使用黑底胶囊。
func resolveGlassDurationTagText(_ duration: String) -> String? {
    let trimmed = duration.trimmingCharacters(in: .whitespacesAndNewlines)
    return trimmed.isEmpty ? nil : trimmed
}

func resolveGlassDurationTagStyle() -> VideoCardCoverDurationStyle {
    resolveVideoCardCoverDurationStyle()
}