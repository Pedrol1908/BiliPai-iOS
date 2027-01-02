import Foundation

/// 上游 download/DirectorySelectionDialog.kt 的 Swift 对照：下载目录选择弹窗（当前路径/上级目录/子目录列表、进入与返回、当前目录可选与新目录按钮可用）。
struct DirectorySelectionEntrySpec: Equatable {
    var name: String
    var path: String
    var isDirectory: Bool
}

struct DirectorySelectionDialogSpec: Equatable {
    var currentPath: String
    var entries: [DirectorySelectionEntrySpec]
    var canGoUp: Bool
    var canSelectCurrent: Bool
    var canCreateFolder: Bool
    var isRoot: Bool
}

func resolveDirectorySelectionDialogSpec(currentPath: String, entries: [(name: String, path: String, isDirectory: Bool)], writeAllowed: Bool) -> DirectorySelectionDialogSpec {
    let specs = entries.map { DirectorySelectionEntrySpec(name: $0.name, path: $0.path, isDirectory: $0.isDirectory) }
    let isRoot = currentPath.isEmpty || currentPath == "/"
    return DirectorySelectionDialogSpec(currentPath: currentPath.isEmpty ? "/" : currentPath, entries: specs, canGoUp: !isRoot, canSelectCurrent: writeAllowed, canCreateFolder: writeAllowed, isRoot: isRoot)
}

func resolveDirectoryParentPath(_ path: String) -> String? {
    let trimmed = path.trimmingCharacters(in: CharacterSet(charactersIn: "/"))
    if trimmed.isEmpty { return nil }
    let components = trimmed.split(separator: "/")
    return components.count <= 1 ? "/" : "/" + components.dropLast().joined(separator: "/")
}