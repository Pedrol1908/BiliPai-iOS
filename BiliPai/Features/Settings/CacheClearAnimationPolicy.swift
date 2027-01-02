import Foundation

/// 上游 settings/ui/CacheClearAnimation.kt 的 Swift 对照：缓存清理进度模型（已完成/总数、完成标记、释放容量文本与默认“正在准备清理”文案）。
let CACHE_CLEAR_PREPARING_MESSAGE = "正在准备清理"

struct CacheClearProgressSpec: Equatable {
    var current: Int64
    var total: Int64
    var isComplete: Bool = false
    var clearedSize: String = ""
    var message: String = CACHE_CLEAR_PREPARING_MESSAGE

    var fraction: Float {
        guard total > 0 else { return isComplete ? 1 : 0 }
        return Float(min(max(Double(current) / Double(total), 0), 1))
    }
}

func resolveCacheClearProgressSpec(current: Int64, total: Int64, clearedSize: String = "", message: String = CACHE_CLEAR_PREPARING_MESSAGE) -> CacheClearProgressSpec {
    let safeTotal = max(total, 0)
    let safeCurrent = min(max(current, 0), safeTotal == 0 ? max(current, 0) : safeTotal)
    return CacheClearProgressSpec(current: safeCurrent, total: safeTotal, isComplete: safeTotal > 0 && safeCurrent >= safeTotal, clearedSize: clearedSize, message: message)
}