import Foundation

/// 上游 WatchLaterPlaybackPolicy.kt 的 Swift 对照：
/// 筛选、排序、已看完判定与稍后再看管理操作。
enum WatchLaterFilter: Int, CaseIterable, Identifiable {
    case all = 0
    case unfinished = 2

    var id: Int { rawValue }
    var label: String { self == .all ? "全部" : "未看完" }
}

enum WatchLaterSortOrder: String, CaseIterable, Identifiable {
    case forward = "FORWARD"
    case reverse = "REVERSE"
    case durationAsc = "DURATION_ASC"
    case durationDesc = "DURATION_DESC"
    case pubdateDesc = "PUBDATE_DESC"
    case viewDesc = "VIEW_DESC"

    var id: String { rawValue }

    var label: String {
        switch self {
        case .forward: return "最近添加"
        case .reverse: return "最早添加"
        case .durationAsc: return "时长最短"
        case .durationDesc: return "时长最长"
        case .pubdateDesc: return "投稿最新"
        case .viewDesc: return "播放最多"
        }
    }

    var requiresServerAscending: Bool { self == .reverse }

    var toggled: WatchLaterSortOrder { self == .forward ? .reverse : .forward }

    static func fromSavedValue(_ value: String) -> WatchLaterSortOrder {
        WatchLaterSortOrder(rawValue: value) ?? .forward
    }
}

enum WatchLaterManagementAction {
    case clearInvalid, clearViewed, clearAll
}

struct WatchLaterPlaybackTarget: Equatable {
    let bvid: String
    let cid: Int64
    let resumePositionMs: Int64
}

enum WatchLaterPlaybackPolicy {
    static func isViewed(_ item: FeedItem) -> Bool {
        let duration = Int64(item.duration?.value ?? 0)
        let progress = Int64(item.progress?.value ?? 0)
        return duration > 0 && progress >= duration
    }

    static func filterItems(_ items: [FeedItem], filter: WatchLaterFilter) -> [FeedItem] {
        switch filter {
        case .all: return items
        case .unfinished: return items.filter { !isViewed($0) }
        }
    }

    static func sortItems(_ items: [FeedItem], order: WatchLaterSortOrder) -> [FeedItem] {
        switch order {
        case .forward:
            return items
        case .reverse:
            return items.reversed()
        case .durationAsc:
            return items.sorted { ($0.duration?.value ?? 0) < ($1.duration?.value ?? 0) }
        case .durationDesc:
            return items.sorted { ($0.duration?.value ?? 0) > ($1.duration?.value ?? 0) }
        case .pubdateDesc:
            return items.sorted { ($0.pubdate?.value ?? 0) > ($1.pubdate?.value ?? 0) }
        case .viewDesc:
            return items.sorted { ($0.stat?.view?.value ?? 0) > ($1.stat?.view?.value ?? 0) }
        }
    }

    /// 服务端已按 FORWARD/REVERSE 返回顺序，界面仅对附加维度做本地排序。
    static func applyDisplaySort(_ items: [FeedItem], order: WatchLaterSortOrder) -> [FeedItem] {
        switch order {
        case .forward, .reverse: return items
        default: return sortItems(items, order: order)
        }
    }

    static func resolveTarget(_ items: [FeedItem], clickedBvid: String) -> WatchLaterPlaybackTarget? {
        guard !clickedBvid.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty,
              let item = items.first(where: { $0.bvid == clickedBvid }) else { return nil }
        let cid = Int64(item.cid?.value ?? 0)
        let progress = Int64(item.progress?.value ?? 0)
        return WatchLaterPlaybackTarget(
            bvid: clickedBvid,
            cid: max(cid, 0),
            resumePositionMs: progress > 0 ? progress * 1000 : 0
        )
    }

    static func itemsAfterManagementAction(_ items: [FeedItem], action: WatchLaterManagementAction) -> [FeedItem] {
        switch action {
        case .clearInvalid: return items
        case .clearViewed: return items.filter { !isViewed($0) }
        case .clearAll: return []
        }
    }

    static func managementConfirmText(action: WatchLaterManagementAction, affectedCount: Int) -> String {
        switch action {
        case .clearInvalid:
            return "确认清理已失效的视频吗？列表会按服务端结果刷新。"
        case .clearViewed:
            return "确认清空已看完的视频吗？本地预计影响 \(affectedCount) 个，实际以服务端记录为准。"
        case .clearAll:
            return "确认清空全部稍后再看吗？本操作会移除当前账号的全部稍后再看视频。"
        }
    }

    static func managementSuccessMessage(action: WatchLaterManagementAction, affectedCount: Int) -> String {
        switch action {
        case .clearInvalid:
            return "已清理失效视频"
        case .clearViewed:
            return affectedCount > 0 ? "已清理 \(affectedCount) 个已看视频" : "已请求清理已看视频"
        case .clearAll:
            return "已清空稍后再看"
        }
    }
}
