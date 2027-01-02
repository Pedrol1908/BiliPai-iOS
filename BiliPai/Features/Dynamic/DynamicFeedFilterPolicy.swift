import Foundation

/// 上游 dynamic/DynamicFeedFilterPolicy.kt 的 Swift 对照：动态类型过滤状态（转发/抽奖/商品/预约/专栏/直播推荐/充电专属）与作者分组过滤。
enum DynamicFeedFilterReason: String, Equatable {
    case forward = "DYNAMIC_FORWARD", article = "DYNAMIC_ARTICLE", live = "DYNAMIC_LIVE", chargingExclusive = "DYNAMIC_CHARGING_EXCLUSIVE", goods = "GOODS_DYNAMIC", reserve = "DYNAMIC_RESERVE", lottery = "DYNAMIC_LOTTERY"
}

struct DynamicFeedFilterState: Equatable {
    var selectedFollowGroupTagId: Int64? = nil
    var hideForward: Bool = false
    var hideLottery: Bool = false
    var hideGoods: Bool = false
    var hideReserve: Bool = false
    var hideArticle: Bool = false
    var hideLiveRcmd: Bool = false
    var hideChargingExclusive: Bool = false

    var hasTypeFilter: Bool {
        hideForward || hideLottery || hideGoods || hideReserve || hideArticle || hideLiveRcmd || hideChargingExclusive
    }
    var isActive: Bool { selectedFollowGroupTagId != nil || hasTypeFilter }
}

struct DynamicFeedFilterItem: Equatable {
    var type: String = ""
    var origType: String? = nil
    var authorMid: Int64 = 0
    var descText: String = ""
    var archiveTitle: String = ""
    var opusTitle: String = ""
    var opusSummaryText: String = ""
    var articleTitle: String = ""
    var isChargingExclusive: Bool = false
    var isOrigChargingExclusive: Bool = false
    var isGoods: Bool = false
    var isOrigGoods: Bool = false
    var isReserve: Bool = false
    var isOrigReserve: Bool = false
    var isLottery: Bool = false
    var isOrigLottery: Bool = false
}

func resolveDynamicTypeFilterReason(item: DynamicFeedFilterItem, filter: DynamicFeedFilterState) -> DynamicFeedFilterReason? {
    if filter.hideForward && item.type == "DYNAMIC_TYPE_FORWARD" { return .forward }
    if filter.hideArticle && (item.type == "DYNAMIC_TYPE_ARTICLE" || item.origType == "DYNAMIC_TYPE_ARTICLE") { return .article }
    if filter.hideLiveRcmd && (item.type == "DYNAMIC_TYPE_LIVE_RCMD" || item.origType == "DYNAMIC_TYPE_LIVE_RCMD") { return .live }
    if filter.hideChargingExclusive && (item.isChargingExclusive || item.isOrigChargingExclusive) { return .chargingExclusive }
    if filter.hideGoods && (item.isGoods || item.isOrigGoods) { return .goods }
    if filter.hideReserve && (item.isReserve || item.isOrigReserve) { return .reserve }
    if filter.hideLottery && (item.isLottery || item.isOrigLottery) { return .lottery }
    return nil
}

func shouldKeepDynamicFeedItem(item: DynamicFeedFilterItem, filter: DynamicFeedFilterState, selectedGroupMemberMids: Set<Int64>?) -> Bool {
    if filter.selectedFollowGroupTagId != nil, let mids = selectedGroupMemberMids {
        if !mids.contains(item.authorMid) { return false }
    }
    return resolveDynamicTypeFilterReason(item: item, filter: filter) == nil
}

func filterDynamicFeedItems(items: [DynamicFeedFilterItem], filter: DynamicFeedFilterState, selectedGroupMemberMids: Set<Int64>?) -> [DynamicFeedFilterItem] {
    if !filter.isActive || items.isEmpty { return items }
    return items.filter { shouldKeepDynamicFeedItem(item: $0, filter: filter, selectedGroupMemberMids: selectedGroupMemberMids) }
}

func extractDynamicFeedFilterText(item: DynamicFeedFilterItem) -> String {
    func ownText(_ values: [String]) -> String {
        values.filter { !$0.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty }.joined(separator: "\n")
    }
    let own = ownText([item.descText, item.archiveTitle, item.opusTitle, item.opusSummaryText, item.articleTitle])
    if let origType = item.origType, !origType.isEmpty { return own }
    return own
}