import Foundation

/// 上游 HomeCoverPreloadWindowPolicy.kt 的 Swift 对照：封面预取近/远场窗口、滚动速度分级与解码字节预算。
let HOME_COVER_PRELOAD_NEAR_ROWS = 1
let HOME_COVER_PRELOAD_FAR_ROWS_MAX = 3
let HOME_COVER_PRELOAD_MAX_ITEMS = 12
let HOME_COVER_PRELOAD_MAX_DECODE_BYTES: Int64 = 10 * 1024 * 1024
let HOME_COVER_PRELOAD_SCROLL_THROTTLE_MS: Int64 = 140
let HOME_COVER_FAST_FLING_ENTER_ROWS_PER_SEC: Float = 7.5
let HOME_COVER_FAST_FLING_EXIT_ROWS_PER_SEC: Float = 3.0
let HOME_COVER_PRELOAD_VISIBLE_ROW_MAX = 8

enum HomeScrollSpeedTier: Equatable { case idle, slowScroll, fastFling }
enum HomeScrollDirection: Equatable { case forward, backward, idle }

struct HomeCoverPreloadWindow: Equatable {
    var near: ClosedRange<Int>? = nil
    var far: ClosedRange<Int>? = nil
    var backward: Bool = false

    var isEmpty: Bool { near == nil && far == nil }
    var tintEnabled: Bool { near != nil }
    var nearCount: Int { Self.countInclusive(near) }
    var farCount: Int { Self.countInclusive(far) }

    private static func countInclusive(_ range: ClosedRange<Int>?) -> Int {
        guard let range else { return 0 }
        return max(range.upperBound - range.lowerBound + 1, 0)
    }
}

func resolveHomeScrollSpeedTier(isScrolling: Bool, rowsPerSecond: Float, previousTier: HomeScrollSpeedTier = .idle) -> HomeScrollSpeedTier {
    if !isScrolling { return .idle }
    let speed = rowsPerSecond.isFinite && rowsPerSecond >= 0 ? rowsPerSecond : 0
    switch previousTier {
    case .fastFling: return speed > HOME_COVER_FAST_FLING_EXIT_ROWS_PER_SEC ? .fastFling : .slowScroll
    case .idle, .slowScroll: return speed >= HOME_COVER_FAST_FLING_ENTER_ROWS_PER_SEC ? .fastFling : .slowScroll
    }
}

func resolveHomeScrollRowsPerSecond(previousAnchorIndex: Int, currentAnchorIndex: Int, columns: Int, elapsedMillis: Int64) -> Float {
    if elapsedMillis <= 0 { return 0 }
    let safeColumns = Float(max(columns, 1))
    let deltaRows = Float(abs(currentAnchorIndex - previousAnchorIndex)) / safeColumns
    return deltaRows * 1000 / Float(elapsedMillis)
}

func resolveHomeCoverPreloadWindow(visibleVideoRange: ClosedRange<Int>?, totalItemCount: Int, columns: Int, visibleRowCount: Int, direction: HomeScrollDirection, isScrolling: Bool, isDataSaverActive: Bool, isLowRamDevice: Bool, isMeteredNetwork: Bool = false, maxItems: Int = HOME_COVER_PRELOAD_MAX_ITEMS, suspendForFastFlingOrMotion: Bool = false) -> HomeCoverPreloadWindow {
    if isDataSaverActive || suspendForFastFlingOrMotion { return HomeCoverPreloadWindow() }
    guard let visibleVideoRange else { return HomeCoverPreloadWindow() }
    if totalItemCount <= 0 { return HomeCoverPreloadWindow() }
    let firstVisibleIndex = visibleVideoRange.lowerBound
    let lastVisibleIndex = visibleVideoRange.upperBound
    if firstVisibleIndex < 0 || lastVisibleIndex >= totalItemCount || firstVisibleIndex > lastVisibleIndex { return HomeCoverPreloadWindow() }
    let effectiveColumns = max(columns, 1)
    let effectiveRows = min(max(visibleRowCount, 1), HOME_COVER_PRELOAD_VISIBLE_ROW_MAX)
    let effectiveFarRows = min(effectiveRows, HOME_COVER_PRELOAD_FAR_ROWS_MAX)
    let effectiveMaxItems = max(maxItems, 0)
    if effectiveMaxItems <= 0 { return HomeCoverPreloadWindow() }
    let isForward = direction != .backward
    let maxIndex = totalItemCount - 1
    let nearCandidate: ClosedRange<Int>?
    if isForward {
        let nearStart = lastVisibleIndex + 1
        if nearStart > maxIndex { nearCandidate = nil }
        else { nearCandidate = nearStart...min(lastVisibleIndex + effectiveColumns, maxIndex) }
    } else {
        let nearEnd = firstVisibleIndex - 1
        if nearEnd < 0 { nearCandidate = nil }
        else { nearCandidate = max(firstVisibleIndex - effectiveColumns, 0)...nearEnd }
    }
    let near: ClosedRange<Int>?
    if let nearCandidate, nearCandidate.count > effectiveMaxItems {
        near = isForward ? nearCandidate.lowerBound...(nearCandidate.lowerBound + effectiveMaxItems - 1) : (nearCandidate.upperBound - effectiveMaxItems + 1)...nearCandidate.upperBound
    } else { near = nearCandidate }
    var far: ClosedRange<Int>? = nil
    if let near, !isScrolling, !isLowRamDevice, !isMeteredNetwork {
        let remainingBudget = effectiveMaxItems - near.count
        if remainingBudget > 0 {
            let farSpan = effectiveColumns * effectiveFarRows
            if isForward {
                let farStart = near.upperBound + 1
                if farStart <= maxIndex {
                    let farEnd = min(farStart + farSpan - 1, maxIndex)
                    if farEnd >= farStart { far = farStart...min(farEnd, farStart + remainingBudget - 1) }
                }
            } else {
                let farEnd = near.lowerBound - 1
                if farEnd >= 0 {
                    let farStart = max(farEnd - farSpan + 1, 0)
                    if farStart <= farEnd { far = max(farStart, farEnd - remainingBudget + 1)...farEnd }
                }
            }
        }
    }
    return HomeCoverPreloadWindow(near: near, far: far, backward: !isForward)
}

func resolveCoverPreloadItemBudget(decodeWidthPx: Int, decodeHeightPx: Int, maxDecodeBytes: Int64 = HOME_COVER_PRELOAD_MAX_DECODE_BYTES) -> Int {
    if decodeWidthPx <= 0 || decodeHeightPx <= 0 { return 0 }
    if maxDecodeBytes <= 0 { return 0 }
    let bytesPerItem = Int64(decodeWidthPx) * Int64(decodeHeightPx) * 4
    if bytesPerItem <= 0 { return 0 }
    return Int(min(maxDecodeBytes / bytesPerItem, Int64(HOME_COVER_PRELOAD_MAX_ITEMS)))
}