import Foundation

/// 上游 video/subtitle/SubtitleFontFile.kt 的 Swift 对照：字幕字体导入校验（ttf/otf/ttc、32MB 上限、非空、临时文件发布）与加载路径安全校验。
let MAX_SUBTITLE_FONT_BYTES: Int64 = 32 * 1024 * 1024
let SUBTITLE_FONT_DIRECTORY_NAME = "subtitle_fonts"
let ALLOWED_SUBTITLE_FONT_EXTENSIONS: Set<String> = ["ttf", "otf", "ttc"]

enum SubtitleFontImportError: Error, Equatable {
    case unsupportedType
    case unreadableSource
    case tooLarge
    case empty
    case saveFailed
}

struct SubtitleFontImportResult: Equatable {
    let fileName: String
    let displayName: String
}

func subtitleFontExtension(of fileName: String) -> String {
    let lower = fileName.lowercased()
    guard let dot = lower.lastIndex(of: ".") else { return "" }
    return String(lower[lower.index(after: dot)...])
}

func validateSubtitleFontImport(fileName: String, byteCount: Int64) throws {
    guard ALLOWED_SUBTITLE_FONT_EXTENSIONS.contains(subtitleFontExtension(of: fileName)) else { throw SubtitleFontImportError.unsupportedType }
    if byteCount > MAX_SUBTITLE_FONT_BYTES { throw SubtitleFontImportError.tooLarge }
    if byteCount <= 0 { throw SubtitleFontImportError.empty }
}

func importSubtitleFont(from sourceURL: URL, filesDirectory: URL, displayName: String? = nil, checkActive: () throws -> Void = {}) throws -> SubtitleFontImportResult {
    let providedName = displayName?.trimmingCharacters(in: .whitespacesAndNewlines) ?? ""
    let name = providedName.isEmpty ? sourceURL.lastPathComponent : providedName
    let ext = subtitleFontExtension(of: name)
    guard ALLOWED_SUBTITLE_FONT_EXTENSIONS.contains(ext) else { throw SubtitleFontImportError.unsupportedType }
    let directory = filesDirectory.appendingPathComponent(SUBTITLE_FONT_DIRECTORY_NAME, isDirectory: true)
    try FileManager.default.createDirectory(at: directory, withIntermediateDirectories: true)
    let temporaryURL = directory.appendingPathComponent("import-\(UUID().uuidString).tmp")
    _ = FileManager.default.createFile(atPath: temporaryURL.path, contents: nil)
    defer { try? FileManager.default.removeItem(at: temporaryURL) }
    guard let input = try? FileHandle(forReadingFrom: sourceURL) else { throw SubtitleFontImportError.unreadableSource }
    defer { try? input.close() }
    let output = try FileHandle(forWritingTo: temporaryURL)
    var total: Int64 = 0
    do {
        while true {
            try checkActive()
            let chunk = try input.read(upToCount: 8192) ?? Data()
            if chunk.isEmpty { break }
            total += Int64(chunk.count)
            if total > MAX_SUBTITLE_FONT_BYTES { throw SubtitleFontImportError.tooLarge }
            try output.write(contentsOf: chunk)
        }
        try output.close()
    } catch {
        try? output.close()
        throw error
    }
    if total <= 0 { throw SubtitleFontImportError.empty }
    let targetURL = directory.appendingPathComponent("\(UUID().uuidString).\(ext)")
    do {
        try FileManager.default.moveItem(at: temporaryURL, to: targetURL)
    } catch {
        throw SubtitleFontImportError.saveFailed
    }
    return SubtitleFontImportResult(fileName: targetURL.lastPathComponent, displayName: name)
}

func loadSubtitleFontURL(filesDirectory: URL, fileName: String) -> URL? {
    let trimmed = fileName.trimmingCharacters(in: .whitespacesAndNewlines)
    if trimmed.isEmpty { return nil }
    if trimmed != (trimmed as NSString).lastPathComponent { return nil }
    let directory = filesDirectory.appendingPathComponent(SUBTITLE_FONT_DIRECTORY_NAME, isDirectory: true)
    let url = directory.appendingPathComponent(trimmed)
    var isDirectory: ObjCBool = false
    guard FileManager.default.fileExists(atPath: url.path, isDirectory: &isDirectory), !isDirectory.boolValue else { return nil }
    return url
}