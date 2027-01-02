import Foundation

/// 上游 settings/share/SettingsSharePolicy.kt 的 Swift 对照：设置分享（文件名时间戳 yyyyMMdd-HHmmss、主题新键 theme_selection_v1 与旧 ui_preset/android_native_variant_v1 导入归一、调试主题值新键优先回退旧键、5 分区扁平化/允许键过滤、导入预览可导入分区与跳过键排序、UI 预设与原生变体值名映射、文件名前缀 bilipai-settings-/bilipai-liquid-glass-）。
let SETTINGS_SHARE_FILE_TIME_FORMAT = "yyyyMMdd-HHmmss"
let SHARE_KEY_THEME_SELECTION = "theme_selection_v1"
let SHARE_KEY_LEGACY_UI_PRESET = "ui_preset"
let SHARE_KEY_LEGACY_ANDROID_NATIVE_VARIANT = "android_native_variant_v1"
let SETTINGS_SHARE_SECTION_KEYS = ["APPEARANCE", "PLAYBACK", "GESTURE", "DANMAKU", "NAVIGATION"]

func normalizeThemeSelectionForImportSpec(appearance: [String: String], resolveStyle: (Int?, Int?) -> String) -> (appearance: [String: String], changed: Bool) {
    let hasLegacy = appearance[SHARE_KEY_LEGACY_UI_PRESET] != nil || appearance[SHARE_KEY_LEGACY_ANDROID_NATIVE_VARIANT] != nil
    if !hasLegacy { return (appearance, false) }
    var next = appearance
    if next[SHARE_KEY_THEME_SELECTION] == nil {
        let uiPreset = jsonElementAsIntSpec(appearance[SHARE_KEY_LEGACY_UI_PRESET])
        let variant = jsonElementAsIntSpec(appearance[SHARE_KEY_LEGACY_ANDROID_NATIVE_VARIANT])
        next[SHARE_KEY_THEME_SELECTION] = resolveStyle(uiPreset, variant)
    }
    next.removeValue(forKey: SHARE_KEY_LEGACY_UI_PRESET)
    next.removeValue(forKey: SHARE_KEY_LEGACY_ANDROID_NATIVE_VARIANT)
    return (next, next != appearance)
}

func resolveDebugThemeValuesSpec(rawSettings: [String: String]) -> (uiPresetValue: Int, androidNativeVariantValue: Int) {
    if let styleName = rawSettings[SHARE_KEY_THEME_SELECTION] {
        if styleName == "MIUIX" { return (1, 1) }
        if styleName == "MATERIAL3" { return (1, 0) }
    }
    return (jsonElementAsIntSpec(rawSettings[SHARE_KEY_LEGACY_UI_PRESET]) ?? 0, jsonElementAsIntSpec(rawSettings[SHARE_KEY_LEGACY_ANDROID_NATIVE_VARIANT]) ?? 0)
}

func jsonElementAsIntSpec(_ element: String?) -> Int? {
    guard let element = element else { return nil }
    return Int(element.trimmingCharacters(in: .whitespacesAndNewlines))
}

func flattenSettingsShareSectionsSpec(_ sections: [String: [String: String]]) -> [String: String] {
    var out: [String: String] = [:]
    for section in SETTINGS_SHARE_SECTION_KEYS {
        if let values = sections[section] { out.merge(values) { _, new in new } }
    }
    return out
}

func filterSettingsShareSectionsSpec(_ sections: [String: [String: String]], allowedKeys: Set<String>) -> [String: [String: String]] {
    var out: [String: [String: String]] = [:]
    for section in SETTINGS_SHARE_SECTION_KEYS {
        out[section] = (sections[section] ?? [:]).filter { allowedKeys.contains($0.key) }
    }
    return out
}

func buildSettingsShareSectionsSpec(rawSettings: [String: String], definitions: [(storageKey: String, section: String)]) -> [String: [String: String]] {
    var byKey: [String: String] = [:]
    for definition in definitions { byKey[definition.storageKey] = definition.section }
    var sections: [String: [String: String]] = [:]
    for key in SETTINGS_SHARE_SECTION_KEYS { sections[key] = [:] }
    for (key, value) in rawSettings {
        guard let section = byKey[key], SETTINGS_SHARE_SECTION_KEYS.contains(section) else { continue }
        sections[section, default: [:]][key] = value
    }
    return sections
}

func resolveUiPresetNameFromValueSpec(_ value: Int) -> String {
    if value == 0 { return "iOS" }
    if value == 1 { return "安卓原生" }
    return "unknown(\(value))"
}

func resolveAndroidNativeVariantNameFromValueSpec(_ value: Int) -> String {
    switch value {
    case 0: return "Material 3"
    case 1: return "Miuix"
    case 2: return "Material 3"
    default: return "unknown(\(value))"
    }
}

func resolveSettingsShareImportPreviewSpec(sections: [String: [String: String]], definitions: [(storageKey: String, section: String)]) -> (importableSections: [String], skippedKeys: [String]) {
    let importableKeys = Set(definitions.map { $0.storageKey })
    let allKeys = flattenSettingsShareSectionsSpec(sections)
    var importableSections: [String] = []
    for definition in definitions where allKeys[definition.storageKey] != nil {
        if !importableSections.contains(definition.section) { importableSections.append(definition.section) }
    }
    let skippedKeys = allKeys.keys.filter { !importableKeys.contains($0) }.sorted()
    return (importableSections, skippedKeys)
}

func buildSettingsShareFileNameSpec(appVersion: String, formattedTimestamp: String) -> String {
    "bilipai-settings-\(appVersion)-\(formattedTimestamp).json"
}

func buildLiquidGlassSettingsShareFileNameSpec(appVersion: String, formattedTimestamp: String) -> String {
    "bilipai-liquid-glass-\(appVersion)-\(formattedTimestamp).json"
}