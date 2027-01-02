import Foundation

/// 上游 login/BiliPaiTransferContent.kt 的 Swift 对照：互传内容清单与选择（设置/JSON 规则/纪念物/JS 插件/BPX 扩展/皮肤六类、空选择校验与按 ID 排序导出）。
struct BiliPaiTransferContentSelectionSpec: Equatable {
    var settings: Bool = false
    var jsonRules: Bool = false
    var keepsakes: Bool = false
    var jsPluginIds: Set<String> = []
    var bpxExtensionIds: Set<String> = []
    var skinIds: Set<String> = []

    var isNothingSelected: Bool {
        !settings && !jsonRules && !keepsakes && jsPluginIds.isEmpty && bpxExtensionIds.isEmpty && skinIds.isEmpty
    }
}

struct BiliPaiTransferItemSpec: Equatable { var id: String; var name: String; var bytes: Int64 }

struct BiliPaiTransferInventorySpec: Equatable {
    var settingCount: Int
    var jsPlugins: [BiliPaiTransferItemSpec]
    var skins: [BiliPaiTransferItemSpec]
    var hasJsonRules: Bool
    var keepsakeCount: Int
    var bpxExtensions: [BiliPaiTransferItemSpec]
}

func validateBiliPaiTransferSelection(_ selection: BiliPaiTransferContentSelectionSpec, contentOnly: Bool) -> String? {
    if selection.isNothingSelected && contentOnly { return "仅转移备份时请至少勾选一项设置或数据" }
    return nil
}

func sortedBiliPaiTransferExportIds(_ ids: Set<String>) -> [String] { ids.sorted() }

func resolveBiliPaiTransferMissingIdError(kind: String, id: String) -> String {
    switch kind {
    case "js": return "所选 JS 插件已不存在：\(id)，请重新选择"
    case "skin": return "所选皮肤已不存在：\(id)，请重新选择"
    case "bpx": return "所选 BPX 扩展已不存在：\(id)，请重新选择"
    default: return "所选内容已不存在：\(id)，请重新选择"
    }
}

func resolveBiliPaiTransferInventorySelectionCount(inventory: BiliPaiTransferInventorySpec, selection: BiliPaiTransferContentSelectionSpec) -> Int {
    var count = 0
    if selection.settings && inventory.settingCount > 0 { count += 1 }
    if selection.jsonRules && inventory.hasJsonRules { count += 1 }
    if selection.keepsakes && inventory.keepsakeCount > 0 { count += 1 }
    let jsIds = Set(inventory.jsPlugins.map { $0.id })
    let skinIds = Set(inventory.skins.map { $0.id })
    let bpxIds = Set(inventory.bpxExtensions.map { $0.id })
    count += selection.jsPluginIds.intersection(jsIds).count
    count += selection.skinIds.intersection(skinIds).count
    count += selection.bpxExtensionIds.intersection(bpxIds).count
    return count
}