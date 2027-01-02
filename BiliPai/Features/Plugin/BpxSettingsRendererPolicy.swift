import Foundation

/// 上游 plugin/bpx/BpxSettingsRenderer.kt 的 Swift 对照：BPX 声明式设置项渲染（10 种字段类型、secret 掩码、错误文案与保存门控）。
struct BpxSettingFieldSpec: Equatable {
    var key: String
    var type: String
    var secret: Bool
    var value: String
}

struct BpxSettingsRendererSpec: Equatable {
    var fieldCount: Int
    var secretFieldCount: Int
    var unknownTypes: [String]
    var hasError: Bool
    var canSave: Bool
}

func isBpxKnownSettingType(_ type: String) -> Bool {
    ["switch", "segment", "select", "choiceChips", "slider", "secret", "url", "stringList", "text", "header"].contains(type)
}

func resolveBpxSettingsRendererSpec(fields: [BpxSettingFieldSpec], saving: Bool, errorMessage: String?) -> BpxSettingsRendererSpec {
    let error = errorMessage?.trimmingCharacters(in: .whitespacesAndNewlines) ?? ""
    let unknown = fields.map { $0.type }.filter { !isBpxKnownSettingType($0) }
    let secretCount = fields.filter { $0.secret || $0.type == "secret" }.count
    return BpxSettingsRendererSpec(fieldCount: fields.count, secretFieldCount: secretCount, unknownTypes: Array(Set(unknown)).sorted(), hasError: !error.isEmpty, canSave: !saving && !fields.isEmpty)
}

func bpxSettingDisplayValue(_ field: BpxSettingFieldSpec, masked: String = "••••••") -> String {
    if field.secret || field.type == "secret" { return field.value.isEmpty ? "" : masked }
    return field.value
}