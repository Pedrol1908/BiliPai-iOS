import Foundation

/// 上游 settings/screen/JsonPluginEditorScreen.kt 的 Swift 对照：JSON 规则插件编辑页（规则列表、启停开关、删除确认、校验失败提示与导入导出）。
struct JsonPluginEditorScreenSpec: Equatable {
    var plugins: [String]
    var enabledIds: [String]
    var isEditing: Bool
    var selectedPluginId: String?
    var showsDeleteConfirm: Bool
    var errorMessage: String?
    var canImport: Bool = true
    var canExport: Bool
}

func resolveJsonPluginEditorScreenSpec(plugins: [String], enabledIds: Set<String>, isEditing: Bool, selectedPluginId: String?, errorMessage: String?) -> JsonPluginEditorScreenSpec {
    let trimmed = errorMessage?.trimmingCharacters(in: .whitespacesAndNewlines) ?? ""
    let selected = selectedPluginId.flatMap { plugins.contains($0) ? $0 : nil }
    return JsonPluginEditorScreenSpec(plugins: plugins, enabledIds: enabledIds.filter { plugins.contains($0) }.sorted(), isEditing: isEditing, selectedPluginId: selected, showsDeleteConfirm: false, errorMessage: trimmed.isEmpty ? nil : trimmed, canExport: !plugins.isEmpty)
}

func shouldConfirmJsonPluginDelete(pluginId: String) -> Bool { !pluginId.isEmpty }
func resolveJsonPluginToggle(enabled: Set<String>, pluginId: String, on: Bool) -> Set<String> {
    var next = enabled
    if on { next.insert(pluginId) } else { next.remove(pluginId) }
    return next
}