import Foundation

/// 上游 EpisodeSheetLayoutPolicy.kt 的 Swift 对照：选集弹层高度按横竖屏与可用高度计算。
enum EpisodeSheetLayoutPolicy {
    static func resolveEpisodeSheetHeightDp(availableHeightDp: Int, landscape: Bool) -> Int {
        let height = max(availableHeightDp, 0)
        let fraction: Float = landscape ? 0.85 : 0.6
        return min(Int((Float(height) * fraction).rounded()), landscape ? 480 : 560)
    }
}