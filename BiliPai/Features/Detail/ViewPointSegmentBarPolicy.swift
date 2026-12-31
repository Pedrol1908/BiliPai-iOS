import Foundation

/// 上游 ViewPointSegmentBarPolicy.kt 的 Swift 对照：章节分段归一化/命中/填充比例、比例/滚动布局选择与常驻章节条显示判定。
struct NormalizedViewPointSegment: Equatable {
    let fromMs: Int64
    let toMs: Int64
    let content: String
    let seekStartMs: Int64

    init(fromMs: Int64, toMs: Int64, content: String, seekStartMs: Int64? = nil) {
        self.fromMs = fromMs
        self.toMs = toMs
        self.content = content
        self.seekStartMs = seekStartMs ?? fromMs
    }
}

enum ChapterBarPosition: Equatable { case top, bottom }
enum ViewPointSegmentBarLayoutMode: Equatable { case proportional, scrollable }

let ViewPointSegmentBarDefaultHeight: Float = 15
let ViewPointSegmentBarProportionalSpacing: Float = 0
let ViewPointSegmentBarScrollableSpacing: Float = 0
let ViewPointSegmentBarScrollableMinChipWidth: Float = 48
let ViewPointSegmentBarScrollableMaxChipWidth: Float = 176
let ViewPointSegmentBarMinChipWidth: Float = 28

func normalizeViewPointSegments(viewPoints: [ViewPoint], durationMs: Int64) -> [NormalizedViewPointSegment] {
    if durationMs <= 0 { return [] }
    let sorted = viewPoints.compactMap { point -> (from: Int64, to: Int64, content: String)? in
        let content = point.content ?? ""
        let from = Int64(point.from?.value ?? 0)
        let to = Int64(point.to?.value ?? 0)
        if content.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty || to <= from { return nil }
        return (from, to, content)
    }.sorted { $0.from < $1.from }
    var result: [NormalizedViewPointSegment] = []
    for point in sorted {
        let seekStart = min(max(point.from, 0), durationMs)
        let lastEnd = result.last?.toMs ?? 0
        let from = max(seekStart, lastEnd)
        let to = min(max(point.to, 0), durationMs)
        if to > from {
            result.append(NormalizedViewPointSegment(fromMs: from, toMs: to, content: point.content, seekStartMs: seekStart))
        }
    }
    return result
}

func findViewPointSegmentIndexAt(segments: [NormalizedViewPointSegment], positionMs: Int64) -> Int {
    if segments.isEmpty { return -1 }
    if let index = segments.lastIndex(where: { positionMs >= $0.fromMs && positionMs < $0.toMs }) { return index }
    let lastIndex = segments.count - 1
    return positionMs >= segments[lastIndex].toMs ? lastIndex : -1
}

func findViewPointSegmentAt(segments: [NormalizedViewPointSegment], positionMs: Int64) -> NormalizedViewPointSegment? {
    let index = findViewPointSegmentIndexAt(segments: segments, positionMs: positionMs)
    return segments.indices.contains(index) ? segments[index] : nil
}

func resolveViewPointSegmentFillFraction(positionMs: Int64, segmentFromMs: Int64, segmentToMs: Int64) -> Float {
    let span = segmentToMs - segmentFromMs
    if span <= 0 || positionMs <= segmentFromMs { return 0 }
    if positionMs >= segmentToMs { return 1 }
    return min(max(Float(positionMs - segmentFromMs) / Float(span), 0), 1)
}

func shouldFloorShortViewPointChips(segments: [NormalizedViewPointSegment], durationMs: Int64, barWidthPx: Float, minChipWidthPx: Float, flooredShareLimit: Float = 0.6) -> Bool {
    if barWidthPx <= 0 || durationMs <= 0 { return false }
    var flooredTotal: Float = 0
    for segment in segments {
        let idealWidth = Float(segment.toMs - segment.fromMs) / Float(durationMs) * barWidthPx
        if idealWidth < minChipWidthPx { flooredTotal += minChipWidthPx }
    }
    return flooredTotal <= barWidthPx * flooredShareLimit
}

func estimateViewPointSegmentReadableWidthPx(content: String, minChipWidthPx: Float, maxChipWidthPx: Float, charWidthPx: Float, horizontalPaddingPx: Float) -> Float {
    if charWidthPx <= 0 { return minChipWidthPx }
    var units: Float = 0
    for ch in content.unicodeScalars { units += ch.value > 0x7F ? 1 : 0.58 }
    let raw = units * charWidthPx + horizontalPaddingPx
    return min(max(raw, minChipWidthPx), max(maxChipWidthPx, minChipWidthPx))
}

func resolveViewPointSegmentBarLayoutMode(segments: [NormalizedViewPointSegment], durationMs: Int64, barWidthPx: Float, minChipWidthPx: Float, spacingPx: Float = 0, flooredShareLimit: Float = 0.45, charWidthPx: Float = 0, horizontalPaddingPx: Float = 0, maxChipWidthPx: Float? = nil) -> ViewPointSegmentBarLayoutMode {
    if segments.count <= 1 || barWidthPx <= 0 || durationMs <= 0 { return .proportional }
    let effectiveWidthPx = max(barWidthPx - spacingPx * Float(segments.count - 1), 0)
    if effectiveWidthPx <= 0 { return .scrollable }
    if Float(segments.count) * minChipWidthPx > effectiveWidthPx { return .scrollable }
    let maxChip = maxChipWidthPx ?? minChipWidthPx * 2.75
    if charWidthPx > 0 && segments.count >= 4 {
        var totalReadableWidthPx: Float = 0
        var truncatedCount = 0
        for segment in segments {
            let readablePx = estimateViewPointSegmentReadableWidthPx(content: segment.content, minChipWidthPx: minChipWidthPx, maxChipWidthPx: maxChip, charWidthPx: charWidthPx, horizontalPaddingPx: horizontalPaddingPx)
            totalReadableWidthPx += readablePx
            let proportionalPx = Float(segment.toMs - segment.fromMs) / Float(durationMs) * effectiveWidthPx
            if proportionalPx < readablePx * 0.88 { truncatedCount += 1 }
        }
        if totalReadableWidthPx > effectiveWidthPx || truncatedCount >= 2 { return .scrollable }
    }
    return shouldFloorShortViewPointChips(segments: segments, durationMs: durationMs, barWidthPx: effectiveWidthPx, minChipWidthPx: minChipWidthPx, flooredShareLimit: flooredShareLimit) ? .proportional : .scrollable
}

func viewPointSegmentFillFraction(segment: NormalizedViewPointSegment, positionMs: Int64) -> Float {
    if positionMs <= segment.fromMs { return 0 }
    if positionMs >= segment.toMs { return 1 }
    return Float(positionMs - segment.fromMs) / Float(segment.toMs - segment.fromMs)
}

func resolveOverlayPersistentChapterBarAlignTop(isFullscreen: Bool, viewportIsLandscape: Bool, chapterBarPosition: ChapterBarPosition = .bottom) -> Bool {
    chapterBarPosition == .top && (!isFullscreen || viewportIsLandscape)
}

func shouldShowOverlayPersistentChapterBar(isPersistentMode: Bool, isFullscreen: Bool, viewportIsLandscape: Bool, controlsVisible: Bool, isScreenLocked: Bool, danmakuComposerVisible: Bool, showViewPointMarkers: Bool, hasViewPoints: Bool, hasTopOverlayOccupied: Bool = false, chapterBarPosition: ChapterBarPosition = .bottom) -> Bool {
    if !isPersistentMode || !showViewPointMarkers || !hasViewPoints { return false }
    if isFullscreen && !viewportIsLandscape { return false }
    if danmakuComposerVisible { return false }
    let alignTop = resolveOverlayPersistentChapterBarAlignTop(isFullscreen: isFullscreen, viewportIsLandscape: viewportIsLandscape, chapterBarPosition: chapterBarPosition)
    if alignTop {
        if controlsVisible || hasTopOverlayOccupied { return false }
    } else {
        if controlsVisible && !isScreenLocked { return false }
    }
    return true
}