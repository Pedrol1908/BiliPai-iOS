import Foundation

/// 上游 HotDanmakuPolicy.kt 的 Swift 对照：高赞弹幕索引（当前时间与前 15 秒）、排序去重与最多 3 条适配。
struct HotDanmakuItem: Equatable { let danmakuId: Int64; let text: String?; let likeCount: Int64; let showAtTime: Int64 }

final class HotDanmakuIndex {
    private let candidates: [(index: Int, item: HotDanmakuItem)]

    init(items: [HotDanmakuItem]) {
        candidates = items.enumerated().compactMap { index, item in
            guard item.danmakuId > 0, let text = item.text, !text.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty, item.likeCount >= 10 else { return nil }
            return (index, item)
        }.sorted { lhs, rhs in
            if lhs.item.showAtTime != rhs.item.showAtTime { return lhs.item.showAtTime < rhs.item.showAtTime }
            return lhs.index < rhs.index
        }
    }

    var isEmpty: Bool { candidates.isEmpty }

    func select(positionMs: Int64) -> [HotDanmakuItem] {
        let endMs = max(positionMs, 0)
        let startMs = max(endMs - 15_000, 0)
        let inWindow = candidates.filter { $0.item.showAtTime >= startMs && $0.item.showAtTime <= endMs }
        let ranked = inWindow.sorted { lhs, rhs in
            if lhs.item.likeCount != rhs.item.likeCount { return lhs.item.likeCount > rhs.item.likeCount }
            if lhs.item.danmakuId != rhs.item.danmakuId { return lhs.item.danmakuId < rhs.item.danmakuId }
            return lhs.index < rhs.index
        }
        var seenIds = Set<Int64>(); var seenTexts = Set<String>(); var result: [HotDanmakuItem] = []
        for entry in ranked {
            guard seenIds.insert(entry.item.danmakuId).inserted else { continue }
            let text = entry.item.text ?? ""
            guard seenTexts.insert(text).inserted else { continue }
            result.append(entry.item)
        }
        return result
    }
}

enum HotDanmakuPolicy {
    static func selectFittingHotDanmaku(items: [HotDanmakuItem], availableWidthPx: Float, minimumGapPx: Float, measureWidthPx: (HotDanmakuItem) -> Float) -> [HotDanmakuItem] {
        var selected: [HotDanmakuItem] = []
        var usedWidth: Float = 0
        for item in items {
            if selected.count >= 3 { break }
            let width = measureWidthPx(item)
            let required = usedWidth + (selected.isEmpty ? 0 : minimumGapPx) + width
            if required > availableWidthPx { break }
            selected.append(item)
            usedWidth = required
        }
        return selected
    }
}