import Foundation

/// 上游 video/screen/RelatedReadingPosition.kt 的 Swift 对照：简介/平板推荐列表独立测量，离开时记录推荐行锚点、返回时按重排后最近行恢复。
enum RelatedListHost: Equatable {
    case intro, tablet

    var headerCount: Int { self == .intro ? 1 : 0 }
    var namespace: String { self == .intro ? "video_related_row" : "tablet_related_row" }

    func rowKey(row: Int, first: RelatedRowVideoRef) -> String {
        "\(namespace):\(row):\(first.bvid):\(first.cid)"
    }
}

struct RelatedVisibleItemInfo: Equatable {
    var index: Int
    var offsetPx: Int
    var key: String
}

struct RelatedReadingPositionState: Equatable {
    private(set) var source: RelatedListHost? = nil
    private(set) var anchor: RelatedRowAnchor? = nil

    mutating func restore(host: RelatedListHost, videos: [RelatedRowVideoRef]) -> (index: Int, scrollOffsetPx: Int)? {
        guard let saved = anchor else { return nil }
        // 单栏状态由详情页持有，双栏推荐页可能在切换页签后重建。
        if source == host && host == .intro { return nil }
        guard let target = saved.indexAfterReorder(videos: videos, firstRowIndex: host.headerCount) else { return nil }
        return (target, -saved.offsetPx)
    }

    mutating func capture(host: RelatedListHost, firstVisibleItemIndex: Int, visibleItems: [RelatedVisibleItemInfo], videos: [RelatedRowVideoRef], columns: Int = RELATED_VIDEO_GRID_COLUMNS) {
        let index = firstVisibleItemIndex
        let row = index - host.headerCount
        if row < 0 {
            // 用户仍在读简介，不能因横屏推荐页默认首行而跳过简介。
            anchor = nil; source = nil; return
        }
        let videoIndex = row * max(columns, 1)
        guard videos.indices.contains(videoIndex) else { return }
        let first = videos[videoIndex]
        if first.bvid.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty { return }
        guard let item = visibleItems.first(where: { $0.index == index }) else { return }
        if item.key != host.rowKey(row: row, first: first) { return }
        if host == .tablet && row == 0 && item.offsetPx == 0 && anchor == nil { return }
        source = host
        anchor = RelatedRowAnchor(bvid: first.bvid, cid: first.cid, row: row, listIndex: index, offsetPx: item.offsetPx)
    }

    mutating func clear() { anchor = nil; source = nil }
}

/// 双栏或非简介选中的列表交替恢复；平板列表非当前选中时仅在切回时恢复。
func shouldRestoreRelatedReadingPosition(host: RelatedListHost, tabletIntroSelected: Bool) -> Bool {
    host == .tablet || !tabletIntroSelected
}

func shouldCaptureRelatedReadingPosition(host: RelatedListHost, tabletIntroSelected: Bool) -> Bool {
    host == .intro || !tabletIntroSelected
}