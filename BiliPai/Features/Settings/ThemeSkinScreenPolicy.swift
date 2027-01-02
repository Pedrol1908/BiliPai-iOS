import Foundation

/// 上游 settings/screen/ThemeSkinScreen.kt 的 Swift 对照：主题皮肤管理页（导入模式默认 FULL_SKIN、导入预览/错误、皮肤包管理弹窗与皮肤设置限制）。
struct ThemeSkinScreenSpec: Equatable {
    var installedSkinCount: Int
    var importMode: String = "FULL_SKIN"
    var isImporting: Bool
    var importError: String?
    var hasImportPreview: Bool
    var hasManagingSkin: Bool
    var hasPendingDelete: Bool
    var canOpenCatalog: Bool = true
}

func resolveThemeSkinScreenSpec(installedSkinCount: Int, isImporting: Bool, importError: String?, hasImportPreview: Bool, hasManagingSkin: Bool, hasPendingDelete: Bool) -> ThemeSkinScreenSpec {
    let error = importError?.trimmingCharacters(in: .whitespacesAndNewlines) ?? ""
    return ThemeSkinScreenSpec(installedSkinCount: max(installedSkinCount, 0), isImporting: isImporting, importError: error.isEmpty ? nil : error, hasImportPreview: hasImportPreview, hasManagingSkin: hasManagingSkin, hasPendingDelete: hasPendingDelete)
}

func shouldAllowThemeSkinImportSpec(isImporting: Bool) -> Bool { !isImporting }