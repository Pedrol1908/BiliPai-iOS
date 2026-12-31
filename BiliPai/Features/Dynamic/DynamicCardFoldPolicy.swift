import Foundation

/// 上游 DynamicCardFoldPolicy.kt 的 Swift 对照：相关动态折叠条/置顶标/风险提示条与展开合并。
enum DynamicCardFoldPolicy {
    static func shouldShowDynamicPinnedTag(_ tag: DynamicTagModule?) -> Bool {
        guard let text = tag?.text else { return false }
        return !text.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty
    }

    static func resolveDynamicFoldStatement(_ fold: DynamicFoldModule?) -> String? {
        guard let statement = fold?.statement.trimmingCharacters(in: .whitespacesAndNewlines), !statement.isEmpty else { return nil }
        return statement
    }

    static func resolveDynamicFoldIds(_ item: DynamicItem) -> [String] {
        var seen = Set<String>()
        var result: [String] = []
        for raw in item.modules.module_fold?.ids ?? [] {
            let id = raw.trimmingCharacters(in: .whitespacesAndNewlines)
            if !id.isEmpty && id != item.id_str && seen.insert(id).inserted { result.append(id) }
        }
        return result
    }

    static func unfoldRelatedDynamicItems(items: [DynamicItem], anchorId: String, loadedItems: [DynamicItem] = [], resolvedFold: DynamicFoldModule? = nil) -> [DynamicItem] {
        if items.isEmpty || anchorId.isEmpty { return items }
        guard let anchorIndex = items.firstIndex(where: { $0.id_str == anchorId }) else { return items }
        let anchor = items[anchorIndex]
        guard let originalFold = anchor.modules.module_fold else { return items }
        let fold = resolvedFold ?? originalFold
        var anchorForIds = anchor
        anchorForIds.modules.module_fold = fold
        let foldedIds = resolveDynamicFoldIds(anchorForIds)
        if foldedIds.isEmpty { return items }
        var available: [String: DynamicItem] = [:]
        for item in loadedItems { available[item.id_str] = item }
        for item in items { available[item.id_str] = item }
        var related: [DynamicItem] = []
        for id in foldedIds {
            if var item = available[id] {
                item.visible = true
                related.append(item)
            }
        }
        if related.isEmpty { return items }
        let remainingIds = foldedIds.filter { available[$0] == nil }
        var nextFold: DynamicFoldModule? = nil
        if !remainingIds.isEmpty {
            var updated = fold
            updated.ids = foldedIds
            updated.statement = "重试加载" + String(remainingIds.count) + "条相关动态"
            nextFold = updated
        }
        let relatedIds = Set(related.map { $0.id_str })
        var result: [DynamicItem] = []
        for item in items {
            if item.id_str == anchorId {
                var updatedAnchor = item
                updatedAnchor.modules.module_fold = nextFold
                result.append(updatedAnchor)
                result.append(contentsOf: related)
            } else if !relatedIds.contains(item.id_str) {
                result.append(item)
            }
        }
        return result
    }

    static func shouldShowDynamicDispute(_ dispute: DynamicDisputeModule?) -> Bool {
        guard let dispute = dispute else { return false }
        return !dispute.title.isEmpty || !dispute.desc.isEmpty
    }
}