import Foundation

/// 上游 video/share/VideoShareCoverService.kt 的 Swift 对照：分享封面准备（低画质关闭、空白封面跳过、按扩展名判 MIME、缓存文件经 FileProvider 分享）。
func resolveVideoShareCoverMimeType(coverUrl: String) -> String {
    let path = (coverUrl.components(separatedBy: "?").first ?? "").lowercased()
    if path.hasSuffix(".png") { return "image/png" }
    if path.hasSuffix(".webp") { return "image/webp" }
    if path.hasSuffix(".gif") { return "image/gif" }
    return "image/jpeg"
}

struct VideoShareCoverFileSpec: Equatable {
    var sourceUrl: String
    var useLowQuality: Bool = false
    var mimeType: String
    var providerAuthoritySuffix: String = ".fileprovider"
}

func resolveVideoShareCoverFileSpec(coverUrl: String, useLowQuality: Bool = false) -> VideoShareCoverFileSpec? {
    let trimmed = coverUrl.trimmingCharacters(in: .whitespacesAndNewlines)
    if trimmed.isEmpty { return nil }
    return VideoShareCoverFileSpec(sourceUrl: trimmed, useLowQuality: false, mimeType: resolveVideoShareCoverMimeType(coverUrl: trimmed))
}

func shouldReturnNilVideoShareCoverWhenDownloadFails() -> Bool { true }