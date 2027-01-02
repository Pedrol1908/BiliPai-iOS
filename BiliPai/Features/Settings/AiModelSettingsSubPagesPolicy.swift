import Foundation

/// 上游 settings/AiModelSettingsSubPages.kt 的 Swift 对照：AI 模型设置子页（共享键、三种子页往返状态与 "page|fromPicker|sourceKey" 序列化恢复）。
let AI_SETTINGS_SHARED_KEY_TOP_ADD = "ai_settings_top_add"
let AI_SETTINGS_SHARED_KEY_BOTTOM_ADD = "ai_settings_bottom_add"

func aiProfileCardSharedKey(profileId: String) -> String { "ai_settings_profile_\(profileId)" }

enum AiSettingsSubPageSpec: String, Equatable, CaseIterable {
    case overview = "OVERVIEW"
    case presetPicker = "PRESET_PICKER"
    case profileEditor = "PROFILE_EDITOR"
}

struct AiSettingsSubDestinationSpec: Equatable {
    var page: AiSettingsSubPageSpec
    var sourceKey: String
    var cameFromPresetPicker: Bool
}

func encodeAiSettingsSubDestination(_ destination: AiSettingsSubDestinationSpec?) -> String {
    guard let destination = destination else { return "" }
    return "\(destination.page.rawValue)|\(destination.cameFromPresetPicker ? "1" : "0")|\(destination.sourceKey)"
}

func decodeAiSettingsSubDestination(_ raw: String) -> AiSettingsSubDestinationSpec? {
    if raw.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty { return nil }
    let parts = raw.split(separator: "|", maxSplits: 2, omittingEmptySubsequences: false).map(String.init)
    guard let pageName = parts.first, let page = AiSettingsSubPageSpec(rawValue: pageName) else { return nil }
    let fromPicker = parts.count > 1 && parts[1] == "1"
    let source = parts.count > 2 ? parts[2].trimmingCharacters(in: .whitespacesAndNewlines) : ""
    return AiSettingsSubDestinationSpec(page: page, sourceKey: source.isEmpty ? AI_SETTINGS_SHARED_KEY_TOP_ADD : source, cameFromPresetPicker: fromPicker)
}

func resolveAiSettingsBackDestination(_ destination: AiSettingsSubDestinationSpec) -> AiSettingsSubDestinationSpec? {
    guard destination.cameFromPresetPicker, destination.page == .profileEditor else { return nil }
    return AiSettingsSubDestinationSpec(page: .presetPicker, sourceKey: destination.sourceKey, cameFromPresetPicker: false)
}