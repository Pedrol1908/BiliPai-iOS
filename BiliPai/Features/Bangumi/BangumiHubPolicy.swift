import Foundation

/// 上游 bangumi/policy/BangumiHubPolicy.kt 的 Swift 对照：番剧频道/索引筛选、搜索分类过滤、返回动作、时间表合并与分页去重。
private let bangumiYearRangeLabel = try! NSRegularExpression(pattern: "^(\\d{4})\\s*[-–~至]\\s*(\\d{4})(年?)$")

struct BangumiIndexChoice: Equatable {
    var label: String
    var keyword: String
    var sort: String? = nil
}

struct BangumiIndexFilterGroupUi: Equatable {
    var field: String
    var label: String
    var choices: [BangumiIndexChoice]
}

struct BangumiIndexOptionInput: Equatable {
    var name: String? = nil
    var field: String? = nil
    var keyword: String? = nil
    var sort: String? = nil
}

struct BangumiIndexFilterGroupInput: Equatable {
    var field: String? = nil
    var name: String? = nil
    var values: [BangumiIndexOptionInput] = []
}

struct BangumiIndexConditionInput: Equatable {
    var order: [BangumiIndexOptionInput] = []
    var filter: [BangumiIndexFilterGroupInput] = []
}

func resolveBangumiIndexChoiceDisplayLabel(group: BangumiIndexFilterGroupUi, choice: BangumiIndexChoice, liquidGlassEnabled: Bool) -> String {
    if !liquidGlassEnabled || (group.field != "year" && !group.label.contains("年")) { return choice.label }
    let ns = choice.label as NSString
    guard let match = bangumiYearRangeLabel.firstMatch(in: choice.label, options: [], range: NSRange(location: 0, length: ns.length)),
          match.numberOfRanges == 4 else { return choice.label }
    guard let firstYear = Int(ns.substring(with: match.range(at: 1))), let secondYear = Int(ns.substring(with: match.range(at: 2))) else { return choice.label }
    if firstYear / 100 != secondYear / 100 { return choice.label }
    let startYear = min(firstYear, secondYear)
    let endYear = max(firstYear, secondYear)
    return "\(startYear)–\(String(format: "%02d", endYear % 100))\(ns.substring(with: match.range(at: 3)))"
}

enum BangumiChannel: Int, CaseIterable, Equatable {
    case bangumi = 1
    case cinema = 2

    var label: String { self == .bangumi ? "番剧" : "影视" }
    var followType: Int { self == .bangumi ? 1 : 2 }
}

enum BangumiHubPage: String, Equatable {
    case home = "HOME", index = "INDEX", follow = "FOLLOW", search = "SEARCH"
}

enum BangumiFollowStatus: Int, CaseIterable, Equatable {
    case want = 1, watching = 2, watched = 3
    var label: String { switch self { case .want: return "想看"; case .watching: return "在看"; case .watched: return "看过" } }
}

enum BangumiIndexCategory: String, CaseIterable, Equatable {
    case bangumi = "BANGUMI"
    case guochuang = "GUOCHUANG"
    case cinemaAll = "CINEMA_ALL"
    case movie = "MOVIE"
    case tvShow = "TV_SHOW"
    case documentary = "DOCUMENTARY"
    case variety = "VARIETY"

    var label: String {
        switch self {
        case .bangumi: return "番剧"
        case .guochuang: return "国创"
        case .cinemaAll: return "全部"
        case .movie: return "电影"
        case .tvShow: return "电视剧"
        case .documentary: return "纪录片"
        case .variety: return "综艺"
        }
    }
    var seasonType: Int? { self == .bangumi ? 1 : (self == .guochuang ? 4 : nil) }
    var indexType: Int? { switch self { case .cinemaAll: return 102; case .movie: return 2; case .tvShow: return 5; case .documentary: return 3; case .variety: return 7; default: return nil } }
}

func bangumiIndexCategoriesForChannel(_ channel: BangumiChannel) -> [BangumiIndexCategory] {
    channel == .bangumi ? [.bangumi] : [.cinemaAll, .movie, .tvShow, .documentary, .variety]
}

func resolveBangumiSearchCategories(_ channel: BangumiChannel) -> [BangumiIndexCategory] {
    channel == .bangumi ? [.bangumi, .guochuang] : bangumiIndexCategoriesForChannel(channel)
}

func resolveDefaultBangumiSearchCategory(channel: BangumiChannel, preferred: BangumiIndexCategory?) -> BangumiIndexCategory {
    let categories = resolveBangumiSearchCategories(channel)
    return preferred.map { categories.contains($0) ? $0 : categories[0] } ?? categories[0]
}

func resolveBangumiSearchSeasonType(_ category: BangumiIndexCategory) -> Int {
    category.seasonType ?? category.indexType ?? 1
}

struct BangumiSearchItemInput: Equatable {
    var seasonType: Int = 0
    var seasonTypeName: String = ""
}

func filterBangumiSearchItems(_ items: [BangumiSearchItemInput], category: BangumiIndexCategory) -> [BangumiSearchItemInput] {
    if category == .cinemaAll { return items }
    let targetType = resolveBangumiSearchSeasonType(category)
    return items.filter { item in
        if item.seasonType > 0 { return item.seasonType == targetType }
        if !item.seasonTypeName.isEmpty { return item.seasonTypeName.contains(category.label) }
        return false
    }
}

enum BangumiBackAction: String, Equatable {
    case clearSelection = "CLEAR_SELECTION"
    case closeSearch = "CLOSE_SEARCH"
    case showHome = "SHOW_HOME"
    case exitScreen = "EXIT_SCREEN"
}

struct BangumiIndexQueryTarget: Equatable {
    var seasonType: Int?
    var indexType: Int?
}

func resolveBangumiChannel(initialType: Int) -> BangumiChannel {
    (initialType == 1 || initialType == 4) ? .bangumi : .cinema
}

func resolveDefaultBangumiIndexCategory(_ channel: BangumiChannel) -> BangumiIndexCategory {
    channel == .bangumi ? .bangumi : .cinemaAll
}

func resolveBangumiIndexQueryTarget(_ category: BangumiIndexCategory) -> BangumiIndexQueryTarget {
    BangumiIndexQueryTarget(seasonType: category.seasonType, indexType: category.indexType)
}

func resolveBangumiBackAction(page: BangumiHubPage, hasSelection: Bool) -> BangumiBackAction {
    if hasSelection { return .clearSelection }
    if page == .search { return .closeSearch }
    if page != .home { return .showHome }
    return .exitScreen
}

func buildBangumiIndexFilterGroups(_ data: BangumiIndexConditionInput) -> [BangumiIndexFilterGroupUi] {
    var groups: [BangumiIndexFilterGroupUi] = []
    var orderChoices: [BangumiIndexChoice] = []
    for option in data.order {
        guard let keyword = option.field?.trimmingCharacters(in: .whitespacesAndNewlines), !keyword.isEmpty else { continue }
        let name = option.name?.trimmingCharacters(in: .whitespacesAndNewlines) ?? ""
        orderChoices.append(BangumiIndexChoice(label: name.isEmpty ? keyword : name, keyword: keyword, sort: option.sort))
    }
    if !orderChoices.isEmpty { groups.append(BangumiIndexFilterGroupUi(field: "order", label: "排序", choices: orderChoices)) }
    for group in data.filter {
        guard let field = group.field?.trimmingCharacters(in: .whitespacesAndNewlines), !field.isEmpty else { continue }
        var choices: [BangumiIndexChoice] = []
        for option in group.values {
            guard let keyword = option.keyword?.trimmingCharacters(in: .whitespacesAndNewlines), !keyword.isEmpty else { continue }
            let name = option.name?.trimmingCharacters(in: .whitespacesAndNewlines) ?? ""
            choices.append(BangumiIndexChoice(label: name.isEmpty ? keyword : name, keyword: keyword))
        }
        if choices.isEmpty { continue }
        let name = group.name?.trimmingCharacters(in: .whitespacesAndNewlines) ?? ""
        groups.append(BangumiIndexFilterGroupUi(field: field, label: name.isEmpty ? field : name, choices: choices))
    }
    return groups
}

func buildDefaultBangumiIndexParams(groups: [BangumiIndexFilterGroupUi]) -> [String: String] {
    var result: [String: String] = [:]
    for group in groups {
        guard let choice = group.choices.first else { continue }
        result[group.field] = choice.keyword
        if group.field == "order", let sort = choice.sort, !sort.isEmpty { result["sort"] = sort }
    }
    return result
}

func updateBangumiIndexParams(current: [String: String], group: BangumiIndexFilterGroupUi, choice: BangumiIndexChoice) -> [String: String] {
    var result = current
    result[group.field] = choice.keyword
    if group.field == "order", let sort = choice.sort, !sort.isEmpty { result["sort"] = sort }
    return result
}

struct BangumiTimelineEpisodeInput: Equatable {
    var episodeId: Int64 = 0
    var seasonId: Int64 = 0
    var pubTs: Int64 = 0
    var cover: String = ""
    var squareCover: String = ""
    var episodeCover: String = ""
    var delay: Int = 0
    var delayIndex: String = ""
    var delayReason: String = ""
    var pubIndex: String = ""
    var published: Int = 1
    var pubTime: String = ""
}

struct BangumiTimelineDayInput: Equatable {
    var date: String = ""
    var dateTs: Int64 = 0
    var dayOfWeek: Int = 0
    var isToday: Int = 0
    var episodes: [BangumiTimelineEpisodeInput] = []
}

private func dedupeTimelineEpisodes(_ episodes: [BangumiTimelineEpisodeInput]) -> [BangumiTimelineEpisodeInput] {
    var seen = Set<String>()
    return episodes.filter { seen.insert("\($0.episodeId)-\($0.seasonId)").inserted }
}

func mergeBangumiTimelineDays(bangumiDays: [BangumiTimelineDayInput], guochuangDays: [BangumiTimelineDayInput]) -> [BangumiTimelineDayInput] {
    var daysByKey: [String: BangumiTimelineDayInput] = [:]
    var order: [String] = []
    let combined = (bangumiDays + guochuangDays).sorted { a, b in
        if a.dateTs != b.dateTs { return a.dateTs < b.dateTs }
        return a.date < b.date
    }
    for day in combined {
        let key = day.date.isEmpty ? String(day.dateTs) : day.date
        if let previous = daysByKey[key] {
            var merged = previous
            let dates = [previous.dateTs, day.dateTs].filter { $0 > 0 }
            merged.dateTs = dates.min() ?? 0
            if merged.dayOfWeek == 0 { merged.dayOfWeek = day.dayOfWeek }
            merged.isToday = max(previous.isToday, day.isToday)
            merged.episodes = dedupeTimelineEpisodes(previous.episodes + day.episodes).sorted { $0.pubTs < $1.pubTs }
            daysByKey[key] = merged
        } else {
            var copy = day
            copy.episodes = dedupeTimelineEpisodes(day.episodes)
            daysByKey[key] = copy
            order.append(key)
        }
    }
    return order.compactMap { daysByKey[$0] }
}

func resolveBangumiTimelineDayLabel(_ day: BangumiTimelineDayInput) -> String {
    let parts = day.date.split(separator: "-")
    let dateLabel: String
    if parts.count >= 2 {
        let month = Int(parts[parts.count - 2]) ?? 0
        let date = Int(parts[parts.count - 1]) ?? 0
        dateLabel = "\(month)-\(date)"
    } else {
        dateLabel = String(day.date.suffix(5))
    }
    let weekday: String
    if day.isToday == 1 { weekday = "今天" }
    else if (1...7).contains(day.dayOfWeek) { weekday = ["周一", "周二", "周三", "周四", "周五", "周六", "周日"][day.dayOfWeek - 1] }
    else { weekday = "" }
    return [dateLabel, weekday].filter { !$0.isEmpty }.joined(separator: " ")
}

func resolveTimelineEpisodeCover(_ episode: BangumiTimelineEpisodeInput, preferEpisodeCover: Bool) -> String {
    let candidates = preferEpisodeCover ? [episode.episodeCover, episode.cover, episode.squareCover] : [episode.cover, episode.squareCover, episode.episodeCover]
    return candidates.first { !$0.isEmpty } ?? ""
}

func resolveTimelineEpisodeUpdateLabel(_ episode: BangumiTimelineEpisodeInput) -> String {
    if episode.delay == 1 && !episode.delayIndex.isEmpty { return episode.delayIndex }
    if !episode.pubIndex.isEmpty { return episode.pubIndex }
    if episode.published == 0 { return "待更新" }
    return ""
}

func resolveTimelineEpisodeScheduleLabel(_ episode: BangumiTimelineEpisodeInput) -> String {
    if episode.delay == 1 && !episode.delayReason.isEmpty { return episode.delayReason }
    if episode.delay == 1 { return "延期" }
    if episode.published == 0 && !episode.pubTime.isEmpty { return "预计 \(episode.pubTime)" }
    return episode.pubTime
}

func updateBangumiSelection(selectedIds: Set<Int64>, seasonId: Int64) -> Set<Int64> {
    if seasonId <= 0 { return selectedIds }
    if selectedIds.contains(seasonId) { return selectedIds.subtracting([seasonId]) }
    return selectedIds.union([seasonId])
}

func mergeBangumiPagedItems<T, K: Hashable>(existing: [T], incoming: [T], reset: Bool, keyOf: (T) -> K) -> [T] {
    let base = reset ? incoming : existing + incoming
    var seen = Set<K>()
    return base.filter { seen.insert(keyOf($0)).inserted }
}