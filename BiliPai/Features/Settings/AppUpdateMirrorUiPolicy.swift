import Foundation

/// 上游 settings/update/AppUpdateMirrorUi.kt 的 Swift 对照：更新镜像设置 UI（镜像列表、选中项、自定义地址校验、测速与保存）。
struct AppUpdateMirrorUiSpec: Equatable {
    var mirrors: [String]
    var selectedMirror: String?
    var customUrl: String
    var customUrlValid: Bool
    var canSave: Bool
    var canTest: Bool
    var expanded: Bool
}

func resolveAppUpdateMirrorUiSpec(mirrors: [String], selectedMirror: String?, customUrl: String, defaultMirror: String?) -> AppUpdateMirrorUiSpec {
    let trimmed = customUrl.trimmingCharacters(in: .whitespacesAndNewlines)
    var valid = false
    if !trimmed.isEmpty, let components = URLComponents(string: trimmed), let scheme = components.scheme?.lowercased(), scheme == "https" || scheme == "http", let host = components.host, !host.isEmpty { valid = true }
    let selection = selectedMirror.flatMap { mirrors.contains($0) ? $0 : nil } ?? defaultMirror
    return AppUpdateMirrorUiSpec(mirrors: mirrors, selectedMirror: selection, customUrl: trimmed, customUrlValid: valid, canSave: selection != nil || valid, canTest: valid || selection != nil, expanded: false)
}

func resolveAppUpdateMirrorTestTarget(useCustom: Bool, customUrl: String, selectedMirror: String?) -> String? {
    if useCustom { return customUrl.isEmpty ? nil : customUrl }
    return selectedMirror
}