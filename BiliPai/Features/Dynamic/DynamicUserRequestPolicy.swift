import Foundation

/// 上游 DynamicUserRequestPolicy.kt 的 Swift 对照：按 UP 过滤动态/结果归属/可见项合并与自动加载判定。
struct DynamicUserRequestItem: Equatable {
    var id_str: String = ""
    var type: String = ""
    var authorMid: Int64 = 0
    var visible: Bool = true
}

enum DynamicUserRequestPolicy {
    private static func shouldIncludeVideoTab(_ item: DynamicUserRequestItem) -> Bool {
        let type = item.type.trimmingCharacters(in: .whitespacesAndNewlines).uppercased()
        return type == "DYNAMIC_TYPE_AV" || type == "DYNAMIC_TYPE_UGC_SEASON"
    }

    private static func shouldIncludeArticleTab(_ item: DynamicUserRequestItem) -> Bool {
        let type = item.type.trimmingCharacters(in: .whitespacesAndNewlines).uppercased()
        return type == "DYNAMIC_TYPE_ARTICLE" || type == "DYNAMIC_TYPE_DRAW" || type == "DYNAMIC_TYPE_WORD"
    }

    private static func itemKey(_ item: DynamicUserRequestItem) -> String {
        if !item.id_str.isEmpty { return item.id_str }
        return item.type + "-" + String(item.authorMid)
    }

    static func filterSelectedUserDynamicItems(items: [DynamicUserRequestItem], logicalTab: Int) -> [DynamicUserRequestItem] {
        if logicalTab == 1 { return items.filter(shouldIncludeVideoTab) }
        if logicalTab == 3 { return items.filter(shouldIncludeArticleTab) }
        return items
    }

    static func shouldApplyUserDynamicsResult(selectedUid: Int64?, requestUid: Int64, activeRequestToken: Int64, requestToken: Int64) -> Bool {
        selectedUid == requestUid && activeRequestToken == requestToken
    }

    static func resolveSelectedUserVisibleItems(timelineItems: [DynamicUserRequestItem], remoteUserItems: [DynamicUserRequestItem], selectedUid: Int64?) -> [DynamicUserRequestItem] {
        guard let selectedUid = selectedUid else { return timelineItems }
        let localMatches = timelineItems.filter { $0.authorMid == selectedUid }
        if remoteUserItems.isEmpty { return localMatches }
        var seen = Set(localMatches.map(itemKey))
        var result = localMatches
        for item in remoteUserItems where seen.insert(itemKey(item)).inserted { result.append(item) }
        return result
    }

    static func shouldAutoLoadSelectedUserDynamics(previousUid: Int64?, nextUid: Int64?, currentItems: [DynamicUserRequestItem], userError: String?) -> Bool {
        if nextUid != previousUid { return true }
        if let userError = userError, !userError.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty { return true }
        return currentItems.isEmpty
    }

    static func shouldReloadSelectedUserDynamics(previousUid: Int64?, nextUid: Int64?, currentItems: [DynamicUserRequestItem], userError: String?) -> Bool {
        shouldAutoLoadSelectedUserDynamics(previousUid: previousUid, nextUid: nextUid, currentItems: currentItems, userError: userError)
    }
}