import Foundation

/// 上游 DynamicDeletePolicy.kt 的 Swift 对照：从 module_more 的三点菜单解析动态删除动作。
struct DynamicDeleteAction: Equatable {
    let dynamicId: String
    let dynType: Int?
    let rid: String?
    let label: String
    let title: String
    let content: String
    let confirmText: String
    let cancelText: String
}

enum DynamicDeletePolicy {
    private static func nonBlank(_ value: String?) -> String? {
        guard let value = value?.trimmingCharacters(in: .whitespacesAndNewlines), !value.isEmpty else { return nil }
        return value
    }

    static func resolveDynamicDeleteAction(_ item: DynamicItem) -> DynamicDeleteAction? {
        guard let deleteItem = item.modules.module_more?.three_point_items.first(where: { $0.type == "THREE_POINT_DELETE" }) else { return nil }
        let params = deleteItem.params
        guard let dynamicId = nonBlank(params?.dyn_id_str) ?? nonBlank(item.id_str) else { return nil }
        let dynType = params?.dyn_type.flatMap { $0 > 0 ? $0 : nil }
        return DynamicDeleteAction(
            dynamicId: dynamicId,
            dynType: dynType,
            rid: nonBlank(params?.rid_str),
            label: nonBlank(deleteItem.label) ?? "删除",
            title: nonBlank(deleteItem.modal?.title) ?? "要删除动态吗？",
            content: nonBlank(deleteItem.modal?.content) ?? "动态删除后将无法恢复，请谨慎操作",
            confirmText: nonBlank(deleteItem.modal?.confirm) ?? "删除",
            cancelText: nonBlank(deleteItem.modal?.cancel) ?? "取消"
        )
    }
}