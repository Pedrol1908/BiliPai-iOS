import Foundation

/// 弹幕类型屏蔽与重复合并（适配上游 DanmakuConfig：allowScroll/allowTop/allowBottom/allowColorful/allowSpecial、mergeDuplicates）
enum DanmakuFilterPolicy {
    struct Options {
        var allowScroll = true
        var allowTop = true
        var allowBottom = true
        var allowColorful = true
        var allowSpecial = true
        var mergeDuplicates = true
        var mergeWindowSeconds = 15
        var mergeCountThreshold = 2
    }

    static func apply(_ items: [DanmakuItem], options: Options) -> [DanmakuItem] {
        let filtered = items.filter { isAllowed($0, options: options) }
        guard options.mergeDuplicates else { return filtered }
        let windowMs = max(0, options.mergeWindowSeconds) * 1000
        let threshold = max(1, options.mergeCountThreshold)
        var clusterStart: [String: Int] = [:]
        var clusterCount: [String: Int] = [:]
        var result: [DanmakuItem] = []
        for item in filtered.sorted(by: { $0.progress < $1.progress }) {
            let key = item.content
            if let start = clusterStart[key], item.progress - start <= windowMs {
                let count = (clusterCount[key] ?? 1) + 1
                clusterCount[key] = count
                // 窗口内重复达到阈值后只保留首条，后续重复丢弃
                if count >= threshold { continue }
                result.append(item)
            } else {
                clusterStart[key] = item.progress
                clusterCount[key] = 1
                result.append(item)
            }
        }
        return result
    }

    static func isAllowed(_ item: DanmakuItem, options: Options) -> Bool {
        if !options.allowColorful && item.color != 0xFFFFFF { return false }
        switch item.mode {
        case 4:
            return options.allowBottom
        case 5:
            return options.allowTop
        case 7, 8, 9:
            return options.allowSpecial
        default:
            return options.allowScroll
        }
    }
}
