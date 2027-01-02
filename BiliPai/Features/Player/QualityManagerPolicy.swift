import Foundation

/// 上游 video/controller/QualityManager.kt 的 Swift 对照：清晰度选择与回退（13 档清晰度标签、由高到低回退链、最接近目标回退与未知档位占位）。
let QUALITY_ID_LABELS: [Int: String] = [
    129: "HDR Vivid", 127: "8K", 126: "杜比视界", 125: "HDR 真彩", 120: "4K", 116: "1080P60",
    112: "1080P+", 100: "智能修复", 80: "1080P", 74: "720P60", 64: "720P", 32: "480P", 16: "360P"
]

let QUALITY_FALLBACK_CHAIN: [Int] = [129, 127, 126, 125, 120, 116, 112, 100, 80, 74, 64, 32, 16]

func resolveQualityLabel(_ qualityId: Int) -> String {
    QUALITY_ID_LABELS[qualityId] ?? "清晰度 \(qualityId)"
}

func resolveQualityFallback(desiredId: Int, availableIds: [Int]) -> Int? {
    if availableIds.contains(desiredId) { return desiredId }
    let chain = QUALITY_FALLBACK_CHAIN
    if let index = chain.firstIndex(of: desiredId) {
        for candidate in chain[(index + 1)...] where availableIds.contains(candidate) { return candidate }
    }
    return availableIds.sorted(by: >).first
}

func resolveClosestQuality(desiredId: Int, availableIds: [Int]) -> Int? {
    guard !availableIds.isEmpty else { return nil }
    return availableIds.min { abs($0 - desiredId) < abs($1 - desiredId) }
}