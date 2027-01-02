import Foundation

/// 上游 settings/screen/SkinCatalogScreen.kt 的 Swift 对照：皮肤目录（5 个筛选项：全部/浅色系/深色系/含动效/已安装、动效 5 能力判定、名称与 id 大小写不敏感搜索与回退元数据 5 字段）。
let SKIN_CATALOG_FILTER_LABELS: [(key: String, label: String)] = [
    ("ALL", "全部"), ("LIGHT", "浅色系"), ("DARK", "深色系"), ("DYNAMIC_EFFECT", "含动效"), ("INSTALLED", "已安装"),
]

struct SkinCatalogEntrySpec: Equatable {
    var id: String
    var displayName: String
    var isDark: Bool
    var hasAnimatedIcons: Bool
    var hasProfileVideo: Bool
    var hasLoadingAnimation: Bool
    var hasLikeEffect: Bool
    var hasPlayerProgress: Bool
    var colorMode: String
    var color: String
    var colorSecondPage: String
    var tailColor: String

    var hasDynamicEffect: Bool {
        hasAnimatedIcons || hasProfileVideo || hasLoadingAnimation || hasLikeEffect || hasPlayerProgress
    }
}

func resolveSkinCatalogFilteredThemesSpec(_ entries: [SkinCatalogEntrySpec], searchQuery: String, filter: String, installedNames: Set<String>) -> [SkinCatalogEntrySpec] {
    let q = searchQuery.trimmingCharacters(in: .whitespacesAndNewlines)
    return entries.filter { entry in
        let matchesQuery = q.isEmpty || entry.displayName.lowercased().contains(q.lowercased()) || entry.id.lowercased().contains(q.lowercased())
        let matchesFilter: Bool
        switch filter {
        case "LIGHT": matchesFilter = !entry.isDark
        case "DARK": matchesFilter = entry.isDark
        case "DYNAMIC_EFFECT": matchesFilter = entry.hasDynamicEffect
        case "INSTALLED": matchesFilter = installedNames.contains(entry.displayName) || installedNames.contains(entry.id)
        default: matchesFilter = true
        }
        return matchesQuery && matchesFilter
    }
}

func resolveSkinCatalogFallbackMetadataFields(_ entry: SkinCatalogEntrySpec) -> [(key: String, value: String)] {
    var properties: [(String, String)] = []
    if !entry.colorMode.isEmpty { properties.append(("color_mode", entry.colorMode)) }
    if !entry.color.isEmpty { properties.append(("color", entry.color)) }
    if !entry.colorSecondPage.isEmpty { properties.append(("color_second_page", entry.colorSecondPage)) }
    if !entry.tailColor.isEmpty { properties.append(("tail_color", entry.tailColor)) }
    return [("id", entry.id), ("name", entry.displayName)] + properties
}