import Foundation

/// 上游 live/LiveContentFilterProjection.kt 的 Swift 对照：直播推荐可见房间计数、自动补页门控与直播屏蔽规则匹配。
let LIVE_RECOMMEND_MIN_VISIBLE_ITEMS = 10
let LIVE_RECOMMEND_MAX_AUTO_BACKFILL_PAGES = 6

struct LiveFilterRoomItem: Equatable {
    let roomId: Int64
    let title: String
    let uname: String
    let areaName: String
    let parentAreaName: String
    let uid: Int64

    init(roomId: Int64 = 0, title: String = "", uname: String = "", areaName: String = "", parentAreaName: String = "", uid: Int64 = 0) {
        self.roomId = roomId
        self.title = title
        self.uname = uname
        self.areaName = areaName
        self.parentAreaName = parentAreaName
        self.uid = uid
    }
}

struct LiveBlockRuleSet: Equatable {
    var keywords: [String] = []
    var titleKeywords: [String] = []
    var upNameKeywords: [String] = []
    var areas: Set<String> = []

    func firstMatch(title: String, upName: String, areaName: String, parentAreaName: String) -> (field: String, rule: String)? {
        let titleLower = title.lowercased()
        for rule in titleKeywords {
            let trimmed = rule.trimmingCharacters(in: .whitespacesAndNewlines).lowercased()
            if !trimmed.isEmpty && titleLower.contains(trimmed) { return ("title", rule) }
        }
        let upLower = upName.lowercased()
        for rule in upNameKeywords {
            let trimmed = rule.trimmingCharacters(in: .whitespacesAndNewlines).lowercased()
            if !trimmed.isEmpty && upLower.contains(trimmed) { return ("upName", rule) }
        }
        if !areas.isEmpty {
            for name in [areaName, parentAreaName] where areas.contains(name) { return ("area", name) }
        }
        let combined = [title, upName, areaName, parentAreaName].joined(separator: "\n").lowercased()
        for rule in keywords {
            let trimmed = rule.trimmingCharacters(in: .whitespacesAndNewlines).lowercased()
            if !trimmed.isEmpty && combined.contains(trimmed) { return ("keyword", rule) }
        }
        return nil
    }
}

struct LiveFilterSnapshot: Equatable {
    var keywordFilteringEnabled: Bool = false
    var liveBlocks: LiveBlockRuleSet = LiveBlockRuleSet()
    var liveAreaBlocksRecommendOnly: Bool = false

    func liveBlockMatch(title: String, upName: String, areaName: String = "", parentAreaName: String = "", ignoreAreas: Bool = false) -> (field: String, rule: String)? {
        if !keywordFilteringEnabled { return nil }
        var rules = liveBlocks
        if ignoreAreas { rules.areas = [] }
        return rules.firstMatch(title: title, upName: upName, areaName: areaName, parentAreaName: parentAreaName)
    }
}

func countVisibleLiveRecommendRooms(rooms: [LiveFilterRoomItem], rules: LiveFilterSnapshot?) -> Int {
    guard let rules = rules else { return rooms.count }
    return rooms.filter { room in
        rules.liveBlockMatch(title: room.title, upName: room.uname, areaName: room.areaName, parentAreaName: room.parentAreaName) == nil
    }.count
}

func shouldAutoBackfillLiveRecommend(isRecommendTab: Bool, visibleCount: Int, targetVisibleCount: Int, hasMore: Bool, isLoading: Bool, isLoadingMore: Bool, hasError: Bool, autoBackfillPagesLoaded: Int, lastAppendAddedRawRooms: Bool = true, maxAutoBackfillPages: Int = LIVE_RECOMMEND_MAX_AUTO_BACKFILL_PAGES) -> Bool {
    isRecommendTab && hasMore && !isLoading && !isLoadingMore && !hasError && lastAppendAddedRawRooms && visibleCount < targetVisibleCount && autoBackfillPagesLoaded < maxAutoBackfillPages
}