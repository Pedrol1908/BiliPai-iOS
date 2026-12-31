import Foundation

/// 上游 TopTabMaterialIconPolicy.kt 的 Swift 对照：顶部栏目 key/中文标签到 SF Symbol 的固定映射。
enum TopTabMaterialIconPolicy {
    static func resolveTopTabMaterialIcon(categoryKey: String) -> String {
        let normalized = categoryKey.trimmingCharacters(in: .whitespacesAndNewlines)
        let lower = normalized.lowercased()
        if lower == "recommend" || normalized == "推荐" { return "house.fill" }
        if lower == "follow" || normalized == "关注" { return "person.2.fill" }
        if lower == "popular" || normalized == "热门" { return "flame.fill" }
        if lower == "anime" || normalized == "番剧" { return "bookmark.fill" }
        if lower == "live" || normalized == "直播" { return "tv.fill" }
        if lower == "game" || normalized == "游戏" { return "gamecontroller.fill" }
        if lower == "knowledge" || normalized == "知识" { return "graduationcap.fill" }
        if lower == "tech" || normalized == "科技" { return "memorychip.fill" }
        return "square.grid.2x2.fill"
    }
}