import Foundation

/// 上游 list/FavoriteFolderManagementActions.kt 的 Swift 对照：收藏夹概览菜单（忙碌禁用；AI 解读、盲盒/选择/随机/稍后再看等入口按可用性显隐与禁用）。
struct FavoriteFolderMenuAction: Equatable {
    var id: String
    var label: String
    var enabled: Bool
}

func resolveFavoriteFolderMenuActions(busy: Bool, canSelect: Bool, canRandomBrowse: Bool, hasRandomBrowse: Bool, hasMealtimeGacha: Bool, canOpenMealtimeGacha: Bool, hasChooseWatchLater: Bool, hasAiAnalysis: Bool) -> [FavoriteFolderMenuAction] {
    if busy { return [] }
    var result: [FavoriteFolderMenuAction] = []
    if hasAiAnalysis { result.append(FavoriteFolderMenuAction(id: "ai_analysis", label: "AI 解读公开收藏夹", enabled: true)) }
    if hasMealtimeGacha { result.append(FavoriteFolderMenuAction(id: "mealtime_gacha", label: "盲盒", enabled: canOpenMealtimeGacha)) }
    if hasChooseWatchLater { result.append(FavoriteFolderMenuAction(id: "choose_watch_later", label: "选择稍后再看", enabled: true)) }
    if hasRandomBrowse { result.append(FavoriteFolderMenuAction(id: "random_browse", label: "随机浏览", enabled: canRandomBrowse)) }
    result.append(FavoriteFolderMenuAction(id: "select", label: "选择", enabled: canSelect))
    result.append(FavoriteFolderMenuAction(id: "create", label: "新建收藏夹", enabled: true))
    return result
}

func shouldDisableFavoriteFolderMenu(busy: Bool) -> Bool { busy }