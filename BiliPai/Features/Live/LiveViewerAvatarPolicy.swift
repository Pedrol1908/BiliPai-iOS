import Foundation

/// 上游 live/components/LiveViewerAvatar.kt 的 Swift 对照：直播间观众头像规范化、空值占位、圆形裁剪与裁剪填充。
struct LiveViewerAvatarSpec: Equatable {
    var url: String?
    var usesPersonPlaceholder: Bool = true
    var circularClip: Bool = true
    var backgroundColorHex: UInt32 = 0xFFE2E6EC
    var contentScaleCrop: Bool = true
    var placeholderOnError: Bool = true
}

func normalizeLiveViewerFaceUrl(_ face: String) -> String {
    let trimmed = face.trimmingCharacters(in: .whitespacesAndNewlines)
    if trimmed.isEmpty { return "" }
    if trimmed.hasPrefix("//") { return "https:" + trimmed }
    if trimmed.lowercased().hasPrefix("http://") { return "https://" + trimmed.dropFirst(7) }
    return trimmed
}

func resolveLiveViewerAvatarSpec(face: String) -> LiveViewerAvatarSpec {
    let normalized = normalizeLiveViewerFaceUrl(face)
    return LiveViewerAvatarSpec(url: normalized.isEmpty ? nil : normalized, usesPersonPlaceholder: true, circularClip: true, backgroundColorHex: 0xFFE2E6EC, contentScaleCrop: true, placeholderOnError: true)
}