import Foundation

/// 上游 dynamic/components/ImagePreviewDialog.kt 的 Swift 对照：图片预览（5 个语义标签、24h 分享缓存、图片 URL 规范化与占位缓存键、分享 MIME、实况视频 URL 四级匹配、原位缩略图 8px 外扩隐藏判定与 Pager 页码唯一键）。
let IMAGE_PREVIEW_BACKDROP_TAG = "image_preview_backdrop"
let IMAGE_PREVIEW_PAGE_TAG = "image_preview_page"
let IMAGE_PREVIEW_COMMENT_PANEL_TAG = "image_preview_comment_panel"
let IMAGE_PREVIEW_ORIGINAL_CHIP_TAG = "image_preview_original_chip"
let IMAGE_PREVIEW_PAGE_INDICATOR_TAG = "image_preview_page_indicator"
let IMAGE_PREVIEW_SHARE_CACHE_MAX_AGE_MS: Int64 = 24 * 60 * 60 * 1000
let IMAGE_PREVIEW_SOURCE_HIDDEN_INFLATE_PX: Float = 8
let BROWSER_USER_AGENT = "Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/120.0.0.0 Safari/537.36"

struct ImagePreviewRectSpec: Equatable {
    let left: Float
    let top: Float
    let width: Float
    let height: Float
}

func doesImagePreviewMatchWindowSpec(requestHostWindowId: Int?, currentHostWindowId: Int) -> Bool {
    guard let requestHostWindowId = requestHostWindowId else { return false }
    return requestHostWindowId == currentHostWindowId
}

func normalizeImageUrlWithoutOriginalSpec(_ rawSrc: String) -> String {
    let trimmed = rawSrc.trimmingCharacters(in: .whitespacesAndNewlines)
    if trimmed.hasPrefix("file://") || trimmed.hasPrefix("content://") { return trimmed }
    if trimmed.hasPrefix("https://") { return trimmed }
    if trimmed.hasPrefix("http://") { return trimmed.replacingOccurrences(of: "http://", with: "https://") }
    if trimmed.hasPrefix("//") { return "https:\(trimmed)" }
    if !trimmed.isEmpty { return "https://\(trimmed)" }
    return ""
}

func normalizeImageUrlSpec(rawSrc: String, resolveOriginalUrl: (String) -> String) -> String {
    resolveOriginalUrl(normalizeImageUrlWithoutOriginalSpec(rawSrc))
}

func resolveImagePreviewPlaceholderCacheKeySpec(rawSrc: String) -> String? {
    let trimmed = rawSrc.trimmingCharacters(in: .whitespacesAndNewlines)
    if trimmed.hasPrefix("file://") || trimmed.hasPrefix("content://") { return trimmed }
    let normalized = normalizeImageUrlWithoutOriginalSpec(rawSrc)
    return normalized.isEmpty ? nil : normalized
}

func resolveImageShareMimeTypeSpec(imageUrl: String, resolveOriginalUrl: (String) -> String) -> String {
    let normalized = normalizeImageUrlSpec(rawSrc: imageUrl, resolveOriginalUrl: resolveOriginalUrl)
    var base = normalized
    if let q = base.firstIndex(of: "?") { base = String(base[..<q]) }
    if let h = base.firstIndex(of: "#") { base = String(base[..<h]) }
    let lower = base.lowercased()
    if lower.hasSuffix(".gif") { return "image/gif" }
    if lower.hasSuffix(".webp") { return "image/webp" }
    if lower.hasSuffix(".png") { return "image/png" }
    return "image/jpeg"
}

func resolveLivePhotoVideoUrlSpec(rawUrl: String, livePhotoVideos: [String: String], normalizeLivePhotoVideoUrl: (String) -> String?, resolveOriginalUrl: (String) -> String) -> String? {
    if livePhotoVideos.isEmpty { return nil }
    let trimmed = rawUrl.trimmingCharacters(in: .whitespacesAndNewlines)
    if !trimmed.isEmpty {
        if let direct = livePhotoVideos[trimmed] { return direct }
        let normalized = normalizeImageUrlSpec(rawSrc: trimmed, resolveOriginalUrl: resolveOriginalUrl)
        if let normalizedHit = livePhotoVideos[normalized] { return normalizedHit }
        if let normalizedVideo = normalizeLivePhotoVideoUrl(trimmed), let normalizedVideoHit = livePhotoVideos[normalizedVideo] { return normalizedVideoHit }
        let stripped = stripLivePhotoUrlSpec(trimmed)
        for (key, value) in livePhotoVideos {
            let keyStripped = stripLivePhotoUrlSpec(key)
            if !keyStripped.isEmpty && (keyStripped == stripped || stripped.hasSuffix(keyStripped) || keyStripped.hasSuffix(stripped)) {
                return value
            }
        }
    }
    return nil
}

func stripLivePhotoUrlSpec(_ url: String) -> String {
    var s = url
    if s.hasPrefix("https:") { s = String(s.dropFirst("https:".count)) }
    if s.hasPrefix("http:") { s = String(s.dropFirst("http:".count)) }
    if let at = s.firstIndex(of: "@") { s = String(s[..<at]) }
    if let q = s.firstIndex(of: "?") { s = String(s[..<q]) }
    return s
}

func shouldHideImagePreviewSourceSpec(sourceKey: String?, activeKey: String?, sourceRect: ImagePreviewRectSpec?, boundsCenterX: Float?, boundsCenterY: Float?) -> Bool {
    if sourceKey != nil && activeKey != nil { return sourceKey == activeKey }
    guard let rect = sourceRect, let cx = boundsCenterX, let cy = boundsCenterY else { return false }
    let inflate = IMAGE_PREVIEW_SOURCE_HIDDEN_INFLATE_PX
    let minX = rect.left - inflate
    let maxX = rect.left + rect.width + inflate
    let minY = rect.top - inflate
    let maxY = rect.top + rect.height + inflate
    return cx >= minX && cx <= maxX && cy >= minY && cy <= maxY
}

func resolveImagePreviewPagerKeySpec(page: Int, images: [String]) -> String {
    let image = (page >= 0 && page < images.count) ? images[page] : ""
    return "\(page):\(image)"
}