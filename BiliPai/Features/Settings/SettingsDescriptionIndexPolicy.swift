import Foundation

/// 上游 settings/SettingsDescriptionIndex.kt 的 Swift 对照：设置静态描述索引（settingId → 描述映射的查找与缺失回退辅助）。
struct SettingsDescriptionIndexLookupSpec: Equatable {
    var settingId: String
    var description: String?
    var found: Bool
}

func resolveSettingsDescriptionLookupSpec(settingId: String, index: [String: String]) -> SettingsDescriptionIndexLookupSpec {
    let trimmed = settingId.trimmingCharacters(in: .whitespacesAndNewlines)
    let value = index[trimmed]?.trimmingCharacters(in: .whitespacesAndNewlines) ?? ""
    return SettingsDescriptionIndexLookupSpec(settingId: trimmed, description: value.isEmpty ? nil : value, found: !value.isEmpty)
}

func describeSettingsIndexCoverageSpec(settingIds: [String], index: [String: String]) -> (covered: Int, missing: [String]) {
    let missing = settingIds.filter { (index[$0] ?? "").trimmingCharacters(in: .whitespacesAndNewlines).isEmpty }
    return (settingIds.count - missing.count, missing)
}