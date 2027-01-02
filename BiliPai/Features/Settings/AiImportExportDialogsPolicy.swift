import Foundation

/// 上游 settings/AiImportExportDialogs.kt 的 Swift 对照：AI 配置导入导出弹窗（通用导入文本可解析门控、批量导入计数确认、导出掩码 API Key）。
struct AiUniversalImportDialogSpec: Equatable {
    var rawText: String
    var canParse: Bool
    var errorMessage: String?
    var showsClipboardAction: Bool = true
}

func resolveAiUniversalImportDialogSpec(initialText: String, errorText: String?) -> AiUniversalImportDialogSpec {
    let text = initialText
    let trimmed = text.trimmingCharacters(in: .whitespacesAndNewlines)
    let error = errorText?.trimmingCharacters(in: .whitespacesAndNewlines) ?? ""
    return AiUniversalImportDialogSpec(rawText: text, canParse: !trimmed.isEmpty, errorMessage: error.isEmpty ? nil : error)
}

struct AiBatchImportConfirmSpec: Equatable {
    var importCount: Int
    var showsConfirmDialog: Bool
    var canConfirm: Bool
    var masksApiKeys: Bool
}

func resolveAiBatchImportConfirmSpec(importCount: Int, hasExistingProfiles: Bool) -> AiBatchImportConfirmSpec {
    AiBatchImportConfirmSpec(importCount: max(importCount, 0), showsConfirmDialog: importCount > 0 && hasExistingProfiles, canConfirm: importCount > 0, masksApiKeys: true)
}

func resolveAiExportConfigFilename(profileCount: Int) -> String {
    profileCount > 1 ? "bilibili-ai-profiles.json" : "bilibili-ai-profile.json"
}