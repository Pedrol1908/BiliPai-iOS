import Foundation

/// 上游 video/screen/VideoDetailParentUiSnapshot.kt 的 Swift 对照：推荐行锚点重排恢复、父页 UI 快照与嵌套返回导航释放门控。
let RELATED_VIDEO_GRID_COLUMNS = 2

struct RelatedRowVideoRef: Equatable {
    let bvid: String
    let cid: Int64
}

/// 仅最近一次点击可提交，切换媒体或离开页面后不再操作旧播放器。
final class RelatedVideoNavigationCommit {
    private var pending: UUID?

    func prepare(commit: @escaping () -> Void) -> () -> Void {
        let request = UUID()
        pending = request
        return { [weak self] in
            guard let self = self, self.pending == request else { return }
            self.pending = nil
            commit()
        }
    }

    func invalidate() {
        pending = nil
    }
}

struct RelatedRowAnchor: Equatable {
    let bvid: String
    let cid: Int64
    let row: Int
    let listIndex: Int
    let offsetPx: Int

    func indexAfterReorder(videos: [RelatedRowVideoRef], firstRowIndex: Int? = nil, columns: Int = RELATED_VIDEO_GRID_COLUMNS) -> Int? {
        let safeColumns = max(columns, 1)
        let baseRowIndex = firstRowIndex ?? (listIndex - row)
        var closest: Int?
        var distance = Int.max
        for (index, video) in videos.enumerated() {
            if video.bvid != bvid || video.cid != cid { continue }
            let currentRow = index / safeColumns
            let delta = abs(currentRow - row)
            if delta < distance {
                closest = baseRowIndex + currentRow
                distance = delta
                if delta == 0 { break }
            }
        }
        return closest
    }
}

struct RelatedVisibleItem: Equatable {
    let row: Int
    let itemIndex: Int
    let offsetPx: Int
}

struct VideoDetailParentUiSnapshot: Equatable {
    let pausedForCollapse: Bool?
    let anchor: RelatedRowAnchor?
    let selectedTabIndex: Int
    let introItemIndex: Int
    let introItemOffsetPx: Int
    let commentItemIndex: Int
    let commentItemOffsetPx: Int
}

func captureRelatedRowAnchor(targetBvid: String, targetCid: Int64, videos: [RelatedRowVideoRef], visibleItems: [RelatedVisibleItem], columns: Int = RELATED_VIDEO_GRID_COLUMNS) -> RelatedRowAnchor? {
    if targetBvid.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty { return nil }
    let safeColumns = max(columns, 1)
    for (index, video) in videos.enumerated() {
        if video.bvid != targetBvid || (targetCid > 0 && video.cid != targetCid) { continue }
        let row = index / safeColumns
        guard let item = visibleItems.first(where: { $0.row == row }) else { continue }
        return RelatedRowAnchor(bvid: video.bvid, cid: video.cid, row: row, listIndex: item.itemIndex, offsetPx: item.offsetPx)
    }
    return nil
}

func captureVideoDetailParentUiSnapshot(pausedForCollapse: Bool?, targetBvid: String, targetCid: Int64, videos: [RelatedRowVideoRef], selectedTabIndex: Int, introItemIndex: Int, introItemOffsetPx: Int, commentItemIndex: Int, commentItemOffsetPx: Int, visibleItems: [RelatedVisibleItem], columns: Int = RELATED_VIDEO_GRID_COLUMNS) -> VideoDetailParentUiSnapshot {
    VideoDetailParentUiSnapshot(
        pausedForCollapse: pausedForCollapse,
        anchor: captureRelatedRowAnchor(targetBvid: targetBvid, targetCid: targetCid, videos: videos, visibleItems: visibleItems, columns: columns),
        selectedTabIndex: max(selectedTabIndex, 0),
        introItemIndex: introItemIndex,
        introItemOffsetPx: introItemOffsetPx,
        commentItemIndex: commentItemIndex,
        commentItemOffsetPx: commentItemOffsetPx
    )
}

/// 恢复简介列表落点：优先按推荐锚点重排后的目标行，失败时回退到原始 index/offset。
func resolveRestoredIntroListTarget(snapshot: VideoDetailParentUiSnapshot, videos: [RelatedRowVideoRef], totalItemCount: Int, columns: Int = RELATED_VIDEO_GRID_COLUMNS) -> (index: Int, scrollOffsetPx: Int)? {
    if let anchor = snapshot.anchor, let target = anchor.indexAfterReorder(videos: videos, columns: columns), target >= 0, target < totalItemCount {
        return (target, -anchor.offsetPx)
    }
    if totalItemCount <= 0 { return nil }
    let safeIndex = min(max(snapshot.introItemIndex, 0), totalItemCount - 1)
    let safeOffset = safeIndex == snapshot.introItemIndex ? max(snapshot.introItemOffsetPx, 0) : 0
    return (safeIndex, safeOffset)
}

/// 父页被覆盖后推荐刷新时，仅在目标行变化时给出跟随滚动目标。
func resolveCoveredRelatedRowFollowTarget(anchor: RelatedRowAnchor, videos: [RelatedRowVideoRef], totalItemCount: Int, columns: Int = RELATED_VIDEO_GRID_COLUMNS) -> (index: Int, scrollOffsetPx: Int)? {
    guard let index = anchor.indexAfterReorder(videos: videos, columns: columns), index >= 0, totalItemCount > 0 else { return nil }
    return (index, -anchor.offsetPx)
}

/// 嵌套返回恢复到父页 HELD 会话，而不是全局 IDLE。
func canReleaseRelatedVideoNavigation(phase: VideoCardTransitionBackgroundPhase, gestureInProgress: Bool, gestureRestoreInProgress: Bool, navigationRunning: Bool = false) -> Bool {
    !navigationRunning && !gestureInProgress && !gestureRestoreInProgress && (phase == .idle || phase == .held)
}