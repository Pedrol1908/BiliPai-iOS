import Foundation

/// 上游 dynamic/components/ImagePreviewPlaceholder.kt 的 Swift 对照：预览占位图沿用缩略图 URL/画质/缓存 extras；优先按来源宽度桶匹配，再按高到低桶回退。
let BILI_IMAGE_WIDTH_BUCKETS: [Int] = [240, 360, 480, 720, 1080, 1440]

func resolveImagePreviewPlaceholderCacheKey(_ source: String) -> String? {
    let trimmed = source.trimmingCharacters(in: .whitespacesAndNewlines)
    return trimmed.isEmpty ? nil : trimmed
}

func resolveCdnWidthBucket(_ widthPx: Int) -> Int {
    BILI_IMAGE_WIDTH_BUCKETS.first { widthPx <= $0 } ?? BILI_IMAGE_WIDTH_BUCKETS.last!
}

/// 候选缓存键顺序：来源宽度桶 → 无尺寸键 → 其余桶按高到低。
func resolveImagePreviewPlaceholderCandidateKeys(source: String, sourceWidthPx: Int?) -> [String] {
    guard let key = resolveImagePreviewPlaceholderCacheKey(source) else { return [] }
    var result: [String] = []
    if let width = sourceWidthPx, width > 0 { result.append("\(key)#w\(resolveCdnWidthBucket(width))") }
    result.append("\(key)#unsized")
    for bucket in BILI_IMAGE_WIDTH_BUCKETS.sorted(by: >) { result.append("\(key)#w\(bucket)") }
    var seen = Set<String>()
    return result.filter { seen.insert($0).inserted }
}

func shouldLoadImagePreviewPlaceholderWhenCacheMissing(_ memoryCacheAvailable: Bool) -> Bool { memoryCacheAvailable }