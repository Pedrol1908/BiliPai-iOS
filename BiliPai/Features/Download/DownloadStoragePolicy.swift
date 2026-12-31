import Foundation

/// 上游 DownloadStoragePolicy.kt 的 Swift 对照：下载/导出文件名清洗、结构化命名、目录与展示路径。
struct DownloadStorageTask: Equatable {
    var title: String = ""
    var ownerName: String = ""
    var groupTitle: String? = nil
    var episodeLabel: String? = nil
    var qualityDesc: String = ""
}

enum DownloadStoragePolicy {
    private static let invalidFileNameCharacters = CharacterSet(charactersIn: "\\/:*?\"<>|\n\r\t")

    private static func sanitizeFileNamePart(_ value: String) -> String {
        var sanitized = ""
        for scalar in value.unicodeScalars {
            if invalidFileNameCharacters.contains(scalar) { sanitized.append("_") } else { sanitized.unicodeScalars.append(scalar) }
        }
        sanitized = sanitized.replacingOccurrences(of: "\\s+", with: " ", options: .regularExpression)
        sanitized = sanitized.replacingOccurrences(of: "_+", with: "_", options: .regularExpression)
        return sanitized.trimmingCharacters(in: CharacterSet(charactersIn: " _. "))
    }

    private static func normalizePath(_ path: String) -> String {
        var normalized = path.replacingOccurrences(of: "\\", with: "/")
        normalized = normalized.replacingOccurrences(of: "/+", with: "/", options: .regularExpression)
        while normalized.hasSuffix("/") && normalized.count > 1 { normalized.removeLast() }
        return normalized
    }

    static func sanitizeLegacyCustomPath(customPath: String?, appScopedRoot: String) -> String? {
        guard let customPath = customPath, !customPath.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty else { return nil }
        if customPath.lowercased().hasPrefix("content://") { return nil }
        let normalizedRoot = normalizePath(appScopedRoot)
        let normalizedPath = normalizePath(customPath)
        if normalizedRoot.isEmpty || normalizedPath.isEmpty { return nil }
        if normalizedPath == normalizedRoot || normalizedPath.hasPrefix(normalizedRoot + "/") { return normalizedPath }
        return nil
    }

    static func buildSafeExportDisplayName(title: String, qualityDesc: String, extension ext: String) -> String {
        let safeTitle = sanitizeFileNamePart(title).isEmpty ? "video" : sanitizeFileNamePart(title)
        let safeQuality = sanitizeFileNamePart(qualityDesc)
        let baseName = safeQuality.isEmpty ? safeTitle : safeTitle + "_" + safeQuality
        var safeExt = ext.trimmingCharacters(in: .whitespacesAndNewlines)
        while safeExt.hasPrefix(".") { safeExt.removeFirst() }
        if safeExt.isEmpty { safeExt = "mp4" }
        return baseName + "." + safeExt
    }

    static func resolveExportAuthorFolderName(_ task: DownloadStorageTask) -> String? {
        let ownerName = sanitizeFileNamePart(task.ownerName)
        let trimmed = String(ownerName.prefix(80)).trimmingCharacters(in: CharacterSet(charactersIn: " _."))
        return trimmed.isEmpty ? nil : trimmed
    }

    static func resolveExportSubfolderName(_ task: DownloadStorageTask) -> String? {
        let groupTitle = sanitizeFileNamePart(task.groupTitle ?? "")
        let trimmed = String(groupTitle.prefix(80)).trimmingCharacters(in: CharacterSet(charactersIn: " _."))
        return trimmed.isEmpty ? nil : trimmed
    }

    static func buildStructuredExportBaseName(_ task: DownloadStorageTask) -> String {
        let safeTitle = sanitizeFileNamePart(task.title).isEmpty ? "video" : sanitizeFileNamePart(task.title)
        let safeEpisode = sanitizeFileNamePart(task.episodeLabel ?? "")
        let safeAuthor = sanitizeFileNamePart(task.ownerName)
        let safeQuality = sanitizeFileNamePart(task.qualityDesc)
        let episodePrefix: String
        if !safeEpisode.isEmpty && !safeTitle.lowercased().hasPrefix(safeEpisode.lowercased()) { episodePrefix = safeEpisode + "_" } else { episodePrefix = "" }
        let suffixParts = [safeAuthor, safeQuality].filter { !$0.isEmpty }
        let suffix = suffixParts.joined(separator: "_")
        let fixedLength = episodePrefix.count + (suffix.isEmpty ? 0 : suffix.count + 1)
        let availableTitleLength = max(160 - fixedLength, 1)
        let trimmedTitle = String(safeTitle.prefix(availableTitleLength))
        var parts: [String] = [episodePrefix + trimmedTitle]
        if !safeAuthor.isEmpty { parts.append(safeAuthor) }
        if !safeQuality.isEmpty { parts.append(safeQuality) }
        let rawBase = parts.joined(separator: "_")
        let limited = String(rawBase.prefix(160)).trimmingCharacters(in: CharacterSet(charactersIn: " _."))
        return limited.isEmpty ? "video" : limited
    }

    static func buildSafeSubtitleExportDisplayName(baseName: String, languageCode: String?, isOnlySubtitle: Bool) -> String {
        let safeBase = sanitizeFileNamePart(baseName).isEmpty ? "video" : sanitizeFileNamePart(baseName)
        if isOnlySubtitle { return safeBase + ".srt" }
        let safeLang = sanitizeFileNamePart(languageCode ?? "")
        return safeLang.isEmpty ? safeBase + ".srt" : safeBase + "." + safeLang + ".srt"
    }

    private static func decodeURLComponent(_ value: String) -> String {
        value.removingPercentEncoding ?? value
    }

    private static func resolveExportTreeDisplayPath(_ treeUri: String) -> String? {
        guard let range = treeUri.range(of: "/tree/") else { return nil }
        var encoded = String(treeUri[range.upperBound...])
        if let query = encoded.firstIndex(of: "?") { encoded = String(encoded[..<query]) }
        if encoded.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty { return nil }
        let documentId = decodeURLComponent(encoded)
        let parts = documentId.split(separator: ":", maxSplits: 1, omittingEmptySubsequences: false).map(String.init)
        let volumeId = parts.first ?? ""
        let relativePath = (parts.count > 1 ? parts[1] : "").trimmingCharacters(in: CharacterSet(charactersIn: "/"))
        let root: String
        if volumeId.lowercased() == "primary" { root = "/storage/emulated/0" } else { root = "/storage/" + volumeId }
        return relativePath.isEmpty ? root : root + "/" + relativePath
    }

    static func resolveDisplayedDownloadLocation(defaultManagedPath: String, customManagedPath: String?, exportTreeUri: String?) -> String {
        if let treeUri = exportTreeUri, !treeUri.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty, let display = resolveExportTreeDisplayPath(treeUri) { return display }
        if let custom = customManagedPath, !custom.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty { return custom }
        return defaultManagedPath
    }
}