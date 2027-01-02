import Foundation

/// 上游 plugin/BiliPaiFeedFilterPlugin.kt 的 Swift 对照：内容过滤插件（31 个广告词与 29 个标题党词、推荐流过滤 19 项默认配置、弹幕分词去重、分区屏蔽词合并/移除与 tname+分区目录名）。
let FILTER_AD_KEYWORDS: [String] = [
    "商业合作", "恰饭", "推广", "广告", "赞助", "植入", "合作推广", "品牌合作", "本期合作", "本视频由",
    "官方活动", "官方推荐", "平台活动", "创作激励", "淘宝", "天猫", "京东", "拼多多", "双十一", "双11",
    "优惠券", "领券", "限时优惠", "好物推荐", "种草", "新游推荐", "游戏推广", "首发", "公测", "不删档",
]
let FILTER_CLICKBAIT_KEYWORDS: [String] = [
    "震惊", "惊呆了", "太厉害了", "绝了", "离谱", "疯了", "价值几万", "价值百万", "价值千万", "一定要看",
    "必看", "看哭了", "泪目", "破防了", "DNA动了", "YYDS", "封神", "炸裂", "神作", "预定年度",
    "史诗级", "99%的人不知道", "你一定不知道", "居然是这样", "原来是这样", "真相了", "曝光", "揭秘", "独家",
]

struct BiliPaiFeedFilterConfigSpec: Equatable {
    var minDurationForRcmd: Int64 = 0
    var minPlayForRcmd: Int64 = 0
    var minLikeRatioForRecommend: Int = 0
    var banWordForRecommend: String = ""
    var enableZoneFilter: Bool = false
    var banWordForZone: String = ""
    var banWordForTag: String = ""
    var exemptFilterForFollowed: Bool = true
    var filterSponsored: Bool = false
    var filterClickbait: Bool = false
    var blockCourseVideos: Bool = false
    var blockChargingVideos: Bool = false
    var applyToHotVideos: Bool = false
    var applyToRankVideos: Bool = false
    var applyToSearch: Bool = false
    var enableDanmakuFilter: Bool = true
    var danmakuBlockedUserIds: String = ""
    var enableDanmakuHighlight: Bool = false
    var danmakuHighlightKeywords: String = "【,】,同传,翻译"
}

func splitDanmakuTokensSpec(_ value: String) -> [String] {
    var seen = Set<String>()
    var result: [String] = []
    for part in value.split(whereSeparator: { ",，\n\r".contains($0) }) {
        let trimmed = part.trimmingCharacters(in: .whitespacesAndNewlines)
        if !trimmed.isEmpty && seen.insert(trimmed).inserted { result.append(trimmed) }
    }
    return result
}

func mergeZoneBlockKeywordsSpec(current: String, added: [String]) -> (text: String, actuallyAdded: [String]) {
    var existing = current.split(separator: "\n").map { $0.trimmingCharacters(in: .whitespacesAndNewlines) }.filter { !$0.isEmpty }
    var addedList: [String] = []
    for word in added.map({ $0.trimmingCharacters(in: .whitespacesAndNewlines) }).filter({ !$0.isEmpty }) {
        if !existing.contains(where: { $0.lowercased() == word.lowercased() }) {
            existing.append(word)
            addedList.append(word)
        }
    }
    return (existing.joined(separator: "\n"), addedList)
}

func removeZoneBlockKeywordsTextSpec(current: String, removed: [String]) -> (text: String, actuallyRemoved: [String]) {
    let targets = removed.map { $0.trimmingCharacters(in: .whitespacesAndNewlines) }.filter { !$0.isEmpty }
    if targets.isEmpty { return (current, []) }
    var kept: [String] = []
    var removedList: [String] = []
    for word in current.split(separator: "\n").map({ $0.trimmingCharacters(in: .whitespacesAndNewlines) }).filter({ !$0.isEmpty }) {
        if targets.contains(where: { $0.lowercased() == word.lowercased() }) { removedList.append(word) } else { kept.append(word) }
    }
    return (kept.joined(separator: "\n"), removedList)
}

func zoneNamesForVideoSpec(tname: String, tid: Int, zoneCatalogNames: [String]) -> [String] {
    var names: [String] = []
    if !tname.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty { names.append(tname) }
    if tid > 0 {
        for name in zoneCatalogNames where !names.contains(name) { names.append(name) }
    }
    return names
}