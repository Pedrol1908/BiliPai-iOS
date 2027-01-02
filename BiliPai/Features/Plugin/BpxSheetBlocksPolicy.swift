import Foundation

/// 上游 plugin/bpx/BpxSheetBlocks.kt 的 Swift 对照：BPX 面板表单/列表/图卡块（字段默认值、switch false、select 取首个选项、提交载荷与错误清空）。
struct BpxSheetFormFieldSpec: Equatable {
    var key: String
    var type: String
    var label: String
    var defaultValue: String?
    var options: [String]
}

struct BpxSheetFormBlockSpec: Equatable {
    var title: String?
    var fields: [BpxSheetFormFieldSpec]
    var callbackAction: String
    var loading: Bool
    var isSubmittable: Bool
}

func resolveBpxFormInitialValues(_ fields: [BpxSheetFormFieldSpec]) -> [String: String] {
    var values: [String: String] = [:]
    for field in fields {
        if let value = field.defaultValue {
            values[field.key] = value
        } else if field.type == "switch" {
            values[field.key] = "false"
        } else if field.type == "select" {
            values[field.key] = field.options.first ?? ""
        } else {
            values[field.key] = ""
        }
    }
    return values
}

func resolveBpxSheetFormBlockSpec(title: String?, fields: [BpxSheetFormFieldSpec], callbackAction: String, loading: Bool) -> BpxSheetFormBlockSpec {
    let trimmedTitle = title?.trimmingCharacters(in: .whitespacesAndNewlines) ?? ""
    let action = callbackAction.trimmingCharacters(in: .whitespacesAndNewlines)
    return BpxSheetFormBlockSpec(title: trimmedTitle.isEmpty ? nil : trimmedTitle, fields: fields, callbackAction: action, loading: loading, isSubmittable: !loading && !action.isEmpty && !fields.isEmpty)
}

func resolveBpxSwitchValue(_ raw: String?) -> Bool { (raw ?? "").lowercased() == "true" }

func bpxFormFieldDisplayLabel(_ field: BpxSheetFormFieldSpec) -> String {
    let label = field.label.trimmingCharacters(in: .whitespacesAndNewlines)
    return label.isEmpty ? field.key : label
}