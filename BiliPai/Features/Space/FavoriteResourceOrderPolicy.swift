import Foundation

/// 上游 FavoriteResourceOrderPolicy.kt 的 Swift 对照：收藏内容排序移动与批量排序 payload 生成。
struct FavoriteDataItem: Equatable {
    var id: Int64 = 0
    var type: Int = 0
    var orderKey: String { String(id) + ":" + String(type) }
}

enum FavoriteResourceOrderPolicy {
    static func moveFavoriteResource(items: [FavoriteDataItem], from: String, to: String) -> [FavoriteDataItem] {
        guard let source = items.firstIndex(where: { $0.orderKey == from }),
              let target = items.firstIndex(where: { $0.orderKey == to }),
              source != target else { return items }
        var copy = items
        let removed = copy.remove(at: source)
        copy.insert(removed, at: target)
        return copy
    }

    static func favoriteResourceOrderPayload(original: [FavoriteDataItem], draft: [FavoriteDataItem]) -> String {
        let originalKeys = original.map { $0.orderKey }
        let targetKeys = draft.map { $0.orderKey }
        precondition(originalKeys.count == Set(originalKeys).count && targetKeys.count == Set(targetKeys).count, "Duplicate favorite resource keys")
        precondition(Set(originalKeys) == Set(targetKeys), "收藏内容已变化，请重新读取")
        precondition(draft.allSatisfy { $0.id > 0 && $0.type > 0 }, "收藏内容身份无效")
        var working = originalKeys
        var operations: [String] = []
        for (index, key) in targetKeys.enumerated() {
            if working[index] != key {
                let previous = index > 0 ? targetKeys[index - 1] : "0:0"
                operations.append(previous + ":" + key)
                if let removeIndex = working.firstIndex(of: key) { working.remove(at: removeIndex) }
                working.insert(key, at: index)
            }
        }
        return operations.joined(separator: ",")
    }
}