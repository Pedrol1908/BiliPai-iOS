import Foundation

/// 上游 settings/LiquidGlassSavedPresets.kt 的 Swift 对照：液态玻璃预设管理（命名校验与长度上限、保存/重命名/删除/应用/导出导入与确认弹窗）。
struct LiquidGlassSavedPresetSpec: Equatable {
    var id: String
    var name: String
    var canApply: Bool
    var canRename: Bool
    var canDelete: Bool
    var canExport: Bool
}

func resolveLiquidGlassSavedPresetName(_ raw: String, maxLength: Int = 24) -> String? {
    let trimmed = raw.trimmingCharacters(in: .whitespacesAndNewlines)
    if trimmed.isEmpty { return nil }
    return String(trimmed.prefix(max(maxLength, 1)))
}

func resolveLiquidGlassSavedPresetSpec(id: String, name: String, existingNames: [String]) -> LiquidGlassSavedPresetSpec {
    let validName = resolveLiquidGlassSavedPresetName(name) != nil
    let duplicate = existingNames.contains(name)
    return LiquidGlassSavedPresetSpec(id: id, name: name, canApply: validName, canRename: validName, canDelete: true, canExport: validName && !duplicate)
}

func shouldConfirmLiquidGlassPresetDelete() -> Bool { true }
func shouldRejectDuplicateLiquidGlassPresetName(_ candidate: String, existing: [String]) -> Bool { existing.contains(candidate) }