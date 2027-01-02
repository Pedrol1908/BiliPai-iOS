import Foundation

/// 上游 partition/PartitionScreen.kt 的 Swift 对照：分区页（21 个全部分区与 21 个分区页签、特殊分区→番剧类型、侧栏 48/4/3/28/3/20dp 常量、24 个分区图标名称映射与默认分区状态）。
struct PartitionCategorySpec: Equatable {
    let id: Int
    let name: String
}

struct PartitionSideRailIconSpec: Equatable {
    let name: String
    let filled: Bool
}

let PARTITION_SIDE_RAIL_ITEM_HEIGHT_DP: Float = 48
let PARTITION_SIDE_RAIL_ITEM_SPACING_DP: Float = 4
let PARTITION_SIDE_RAIL_MD3_UNDERLINE_WIDTH_DP: Float = 3
let PARTITION_SIDE_RAIL_MD3_UNDERLINE_HEIGHT_DP: Float = 28
let PARTITION_SIDE_RAIL_MD3_UNDERLINE_START_PADDING_DP: Float = 3
let PARTITION_VIDEO_LIST_MAX_PUSH_DP: Float = 20
let PARTITION_RANKING_CACHE_MAX_ENTRIES = 6

let ALL_PARTITIONS_SPEC: [PartitionCategorySpec] = [
    PartitionCategorySpec(id: 1, name: "动画"),
    PartitionCategorySpec(id: 13, name: "番剧"),
    PartitionCategorySpec(id: 167, name: "国创"),
    PartitionCategorySpec(id: 3, name: "音乐"),
    PartitionCategorySpec(id: 129, name: "舞蹈"),
    PartitionCategorySpec(id: 4, name: "游戏"),
    PartitionCategorySpec(id: 36, name: "知识"),
    PartitionCategorySpec(id: 188, name: "科技"),
    PartitionCategorySpec(id: 234, name: "运动"),
    PartitionCategorySpec(id: 223, name: "汽车"),
    PartitionCategorySpec(id: 160, name: "生活"),
    PartitionCategorySpec(id: 211, name: "美食"),
    PartitionCategorySpec(id: 217, name: "动物圈"),
    PartitionCategorySpec(id: 119, name: "鬼畜"),
    PartitionCategorySpec(id: 155, name: "时尚"),
    PartitionCategorySpec(id: 202, name: "资讯"),
    PartitionCategorySpec(id: 5, name: "娱乐"),
    PartitionCategorySpec(id: 23, name: "电影"),
    PartitionCategorySpec(id: 11, name: "电视剧"),
    PartitionCategorySpec(id: 177, name: "纪录片"),
    PartitionCategorySpec(id: 181, name: "影视"),
]

let PARTITION_TABS_SPEC: [PartitionCategorySpec] = [
    PartitionCategorySpec(id: 0, name: "全站"),
    PartitionCategorySpec(id: 13, name: "番剧"),
    PartitionCategorySpec(id: 167, name: "国创"),
    PartitionCategorySpec(id: 1, name: "动画"),
    PartitionCategorySpec(id: 3, name: "音乐"),
    PartitionCategorySpec(id: 129, name: "舞蹈"),
    PartitionCategorySpec(id: 4, name: "游戏"),
    PartitionCategorySpec(id: 36, name: "知识"),
    PartitionCategorySpec(id: 188, name: "科技"),
    PartitionCategorySpec(id: 234, name: "运动"),
    PartitionCategorySpec(id: 223, name: "汽车"),
    PartitionCategorySpec(id: 211, name: "美食"),
    PartitionCategorySpec(id: 217, name: "动物"),
    PartitionCategorySpec(id: 119, name: "鬼畜"),
    PartitionCategorySpec(id: 155, name: "时尚"),
    PartitionCategorySpec(id: 5, name: "娱乐"),
    PartitionCategorySpec(id: 181, name: "影视"),
    PartitionCategorySpec(id: 177, name: "记录"),
    PartitionCategorySpec(id: 23, name: "电影"),
    PartitionCategorySpec(id: 11, name: "剧集"),
    PartitionCategorySpec(id: -7, name: "综艺"),
]

func resolvePartitionBangumiTypeSpec(partitionId: Int) -> Int? {
    switch partitionId {
    case 13: return 1
    case 167: return 4
    case 23: return 2
    case 11: return 5
    case -7: return 7
    case 177: return 3
    default: return nil
    }
}

func resolvePartitionSideRailIconNameSpec(partitionId: Int, selected: Bool) -> PartitionSideRailIconSpec {
    let name: String
    switch partitionId {
    case 0: name = "grid_view"
    case 1: name = "animation"
    case 13: name = "tv"
    case 167: name = "flag"
    case 3: name = "music_note"
    case 129: name = "directions_run"
    case 4: name = "sports_esports"
    case 36: name = "lightbulb"
    case 188: name = "smart_toy"
    case 234: name = "sports_soccer"
    case 223: name = "directions_car"
    case 160: name = "home"
    case 211: name = "restaurant"
    case 217: name = "pets"
    case 119, 5: name = "theater_comedy"
    case 155: name = "checkroom"
    case 202: name = "newspaper"
    case 23: name = "movie"
    case 11: name = "tv"
    case -7: name = "theater_comedy"
    case 177: name = "ondemand_video"
    case 181: name = "local_movies"
    default: name = "grid_view"
    }
    return PartitionSideRailIconSpec(name: name, filled: selected)
}

func resolvePartitionSideRailIndicatorHorizontalPaddingSpec(contentStartDp: Float, contentEndDp: Float) -> (start: Float, end: Float) {
    (contentStartDp, contentEndDp)
}

func defaultPartitionFeedSelectionSpec() -> PartitionCategorySpec {
    PARTITION_TABS_SPEC[0]
}