import Foundation

/// 上游 video/ui/components/PlayerMenuEditor.kt 的 Swift 对照：播放器自定义菜单（标题、底栏/更多三种放置文案、顺序合并去重、可见性判定与退出拦截）。
let PLAYER_MENU_EDITOR_TITLE = "自定义菜单"

func resolvePlayerBottomControlPlacementLabel(placement: String?, showInMenuByDefault: Bool, hiddenInMore: Bool) -> String {
    if placement == "BOTTOM_BAR" { return "仅底栏" }
    if placement == "MORE_MENU" { return "仅「更多」" }
    if !showInMenuByDefault { return "仅底栏" }
    return hiddenInMore ? "默认不显示在「更多」" : "默认两处都显示"
}

func orderPlayerMenuEntryIds(order: [String], defaultIds: [String]) -> [String] {
    let known = Set(defaultIds)
    let ordered = order.filter { known.contains($0) }
    var seen = Set<String>()
    var result: [String] = []
    for id in ordered + defaultIds where !seen.contains(id) {
        seen.insert(id)
        result.append(id)
    }
    return result
}

func visiblePlayerMenuEntryIds(order: [String], defaultIds: [String], availableIds: Set<String>, overflowIds: Set<String>, hiddenIds: Set<String>, bottomPlacements: [String: String]) -> [String] {
    orderPlayerMenuEntryIds(order: order, defaultIds: defaultIds).filter { id in
        guard availableIds.contains(id) else { return false }
        if overflowIds.contains(id) { return true }
        if bottomPlacements[id] == "BOTTOM_BAR" { return false }
        if bottomPlacements[id] == "MORE_MENU" { return true }
        return !hiddenIds.contains(id)
    }
}

struct PlayerMenuEditorExitGuardSpec: Equatable {
    var dirty: Bool
    var saving: Bool
    var canExitImmediately: Bool
    var showsDiscardConfirm: Bool
}

func resolvePlayerMenuEditorExitGuardSpec(dirty: Bool, saving: Bool) -> PlayerMenuEditorExitGuardSpec {
    PlayerMenuEditorExitGuardSpec(dirty: dirty, saving: saving, canExitImmediately: !dirty && !saving, showsDiscardConfirm: dirty && !saving)
}