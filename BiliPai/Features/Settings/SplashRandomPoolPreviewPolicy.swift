import Foundation

/// 上游 SplashRandomPoolPreviewPolicy.kt 的 Swift 对照：开屏随机池预览去重截取。
struct SplashRandomPoolPreviewState: Equatable {
    let totalCount: Int
    let previewUris: [String]
}

enum SplashRandomPoolPreviewPolicy {
    static func resolvePreviewState(poolUris: [String], maxPreviewCount: Int = 3) -> SplashRandomPoolPreviewState {
        var seen = Set<String>()
        var normalized: [String] = []
        for raw in poolUris {
            let value = raw.trimmingCharacters(in: .whitespacesAndNewlines)
            if !value.isEmpty && seen.insert(value).inserted { normalized.append(value) }
        }
        return SplashRandomPoolPreviewState(totalCount: normalized.count, previewUris: Array(normalized.prefix(max(maxPreviewCount, 0))))
    }
}