import Foundation

/// 上游 settings/screen/JsonRuleSourceEditorScreen.kt 的 Swift 对照：JSON 规则源码编辑页（源码校验、错误信息、脏状态、保存/取消/返回确认与默认新建模板）。
struct JsonRuleSourceEditorSpec: Equatable {
    var sourceText: String
    var isValid: Bool
    var validationMessage: String?
    var isDirty: Bool
    var canSave: Bool
    var isSaving: Bool
    var errorMessage: String?
}

func resolveJsonRuleSourceEditorSpec(sourceText: String, originalText: String, isSaving: Bool, saveError: String?) -> JsonRuleSourceEditorSpec {
    let trimmed = sourceText.trimmingCharacters(in: .whitespacesAndNewlines)
    let validation: String?
    if trimmed.isEmpty {
        validation = "规则源码不能为空"
    } else if let data = trimmed.data(using: .utf8), (try? JSONSerialization.jsonObject(with: data, options: [])) is [String: Any] {
        validation = nil
    } else {
        validation = "请检查 JSON 语法"
    }
    let dirty = sourceText != originalText
    let trimmedError = saveError?.trimmingCharacters(in: .whitespacesAndNewlines) ?? ""
    return JsonRuleSourceEditorSpec(sourceText: sourceText, isValid: validation == nil, validationMessage: validation, isDirty: dirty, canSave: validation == nil && dirty && !isSaving, isSaving: isSaving, errorMessage: trimmedError.isEmpty ? nil : trimmedError)
}

func shouldConfirmDiscardJsonRuleChanges(isDirty: Bool) -> Bool { isDirty }