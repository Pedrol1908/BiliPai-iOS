import Foundation

/// 上游 dynamic/components/DynamicUserAvatarRequest.kt 的 Swift 对照：动态头像解码尺寸钳制（48–256px）、精确裁剪与关闭淡入。
struct DynamicUserAvatarRequestSpec: Equatable {
    var url: String?
    var decodeSizePx: Int
    var precisionExact: Bool = true
    var scaleFill: Bool = true
    var crossfade: Bool = false
}

func resolveDynamicUserAvatarDecodeSizePx(density: Float) -> Int {
    let raw = Int((max(density, 1) * 48).rounded())
    return min(max(raw, 48), 256)
}

func resolveDynamicSidebarUserAvatarUrl(_ face: String) -> String {
    let trimmed = face.trimmingCharacters(in: .whitespacesAndNewlines)
    if trimmed.isEmpty { return "" }
    if trimmed.hasPrefix("//") { return "https:" + trimmed }
    if trimmed.lowercased().hasPrefix("http://") { return "https://" + trimmed.dropFirst(7) }
    return trimmed
}

func buildDynamicUserAvatarRequestSpec(face: String, decodeSizePx: Int) -> DynamicUserAvatarRequestSpec {
    let url = resolveDynamicSidebarUserAvatarUrl(face)
    return DynamicUserAvatarRequestSpec(url: url.isEmpty ? nil : url, decodeSizePx: min(max(decodeSizePx, 48), 256))
}