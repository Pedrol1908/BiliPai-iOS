import Foundation

/// 上游 video/danmaku/DanmakuMerger.kt 的 Swift 对照：按内容分组、固定时间窗口聚类合并重复弹幕并标记 xN 计数。
struct DanmakuMergeItem: Equatable {
    var text: String
    var showAtTime: Int64
    var likeCount: Int = 0
    var textColor: Int = 0xFFFFFF
    var textSizeScale: Float = 1
    var textSize: Float = 0
    var layerType: Int = 0
    var typeface: Int = 0
    var duplicateCount: Int = 1
    var mergedOriginalText: String? = nil

    init(text: String, showAtTime: Int64, likeCount: Int = 0, textColor: Int = 0xFFFFFF, textSizeScale: Float = 1, textSize: Float = 0, layerType: Int = 0, typeface: Int = 0, duplicateCount: Int = 1, mergedOriginalText: String? = nil) {
        self.text = text
        self.showAtTime = showAtTime
        self.likeCount = likeCount
        self.textColor = textColor
        self.textSizeScale = textSizeScale
        self.textSize = textSize
        self.layerType = layerType
        self.typeface = typeface
        self.duplicateCount = duplicateCount
        self.mergedOriginalText = mergedOriginalText
    }
}

enum DanmakuMerger {
    static func merge(_ list: [DanmakuMergeItem], intervalMs: Int64 = 15_000, countThreshold: Int = 2, suppressThreshold: Int = 0, mergeIntoSingle: Bool = true) -> (standard: [DanmakuMergeItem], advanced: [String]) {
        if list.isEmpty { return (list, []) }
        let normalizedCountThreshold = max(countThreshold, 2)
        let normalizedSuppressThreshold = max(suppressThreshold, 0)
        var standardList: [DanmakuMergeItem] = []
        var grouped: [String: [DanmakuMergeItem]] = [:]
        var order: [String] = []
        for item in list {
            if grouped[item.text] == nil { order.append(item.text) }
            grouped[item.text, default: []].append(item)
        }
        func processBatch(_ batch: [DanmakuMergeItem]) {
            if batch.isEmpty { return }
            if normalizedSuppressThreshold > 0 && batch.count >= normalizedSuppressThreshold { return }
            if batch.count == 1 {
                standardList.append(batch[0])
            } else if !mergeIntoSingle {
                standardList.append(contentsOf: batch)
            } else {
                standardList.append(combineBatch(batch, countThreshold: normalizedCountThreshold))
            }
        }
        for text in order {
            let items = grouped[text] ?? []
            if items.count == 1 {
                standardList.append(items[0])
                continue
            }
            var currentBatch: [DanmakuMergeItem] = []
            for item in items {
                if currentBatch.isEmpty {
                    currentBatch.append(item)
                } else if item.showAtTime - currentBatch[0].showAtTime <= intervalMs {
                    currentBatch.append(item)
                } else {
                    processBatch(currentBatch)
                    currentBatch = [item]
                }
            }
            if !currentBatch.isEmpty { processBatch(currentBatch) }
        }
        standardList.sort { $0.showAtTime < $1.showAtTime }
        return (standardList, [])
    }

    private static func combineBatch(_ batch: [DanmakuMergeItem], countThreshold: Int) -> DanmakuMergeItem {
        if batch.count == 1 { return batch[0] }
        let base = batch[0]
        let count = batch.count
        var merged = base
        merged.duplicateCount = count
        merged.mergedOriginalText = base.mergedOriginalText ?? base.text
        merged.likeCount = batch.reduce(0) { $0 + $1.likeCount }
        merged.text = count >= countThreshold ? "\(base.text) x\(count)" : base.text
        merged.showAtTime = base.showAtTime
        merged.textColor = base.textColor
        merged.textSizeScale = base.textSizeScale
        merged.textSize = base.textSize
        merged.layerType = base.layerType
        merged.typeface = base.typeface
        return merged
    }
}