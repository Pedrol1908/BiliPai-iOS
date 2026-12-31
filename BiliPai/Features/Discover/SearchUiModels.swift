import Foundation

/// 上游 search/SearchUiModels.kt 的 Swift 对照：搜索热词/联想模型、本地历史与远端联想合并、HTML 标记清理与紧凑计数格式化。
struct SearchKeywordUiModel: Equatable {
    var keyword: String
    var title: String
    var subtitle: String? = nil
    var iconUrl: String? = nil
    var showLiveBadge: Bool = false

    init(keyword: String, title: String? = nil, subtitle: String? = nil, iconUrl: String? = nil, showLiveBadge: Bool = false) {
        self.keyword = keyword
        self.title = title ?? keyword
        self.subtitle = subtitle
        self.iconUrl = iconUrl
        self.showLiveBadge = showLiveBadge
    }
}

/// 联想条目来源：关键词、历史词、UP 主直达、番剧影视直达或动态页关注 UP。
enum SearchSuggestionKind: String, Equatable {
    case keyword = "KEYWORD"
    case followedUp = "FOLLOWED_UP"
    case upDirect = "UP_DIRECT"
    case pgcDirect = "PGC_DIRECT"
}

func shouldLoadSearchAutocompleteSuggestions(query: String, autocompleteEnabled: Bool) -> Bool {
    autocompleteEnabled && !query.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty
}

struct SearchSuggestionUiModel: Equatable {
    var keyword: String
    var richText: String
    var avatarUrl: String? = nil
    var uid: Int64? = nil
    var kind: SearchSuggestionKind = .keyword
    var isHistory: Bool = false
    var showFillBackArrow: Bool = false
    var subtitle: String? = nil
    var badges: [String] = []
    var seasonId: Int64? = nil
    var roomId: Int64? = nil
    var isLive: Bool = false
    var rating: Double? = nil
    var level: Int? = nil
    var isSeniorMember: Bool = false
    var officialVerifyType: Int = -1

    init(keyword: String, richText: String? = nil, avatarUrl: String? = nil, uid: Int64? = nil, kind: SearchSuggestionKind = .keyword, isHistory: Bool = false, showFillBackArrow: Bool = false, subtitle: String? = nil, badges: [String] = [], seasonId: Int64? = nil, roomId: Int64? = nil, isLive: Bool = false, rating: Double? = nil, level: Int? = nil, isSeniorMember: Bool = false, officialVerifyType: Int = -1) {
        self.keyword = keyword
        self.richText = richText ?? keyword
        self.avatarUrl = avatarUrl
        self.uid = uid
        self.kind = kind
        self.isHistory = isHistory
        self.showFillBackArrow = showFillBackArrow
        self.subtitle = subtitle
        self.badges = badges
        self.seasonId = seasonId
        self.roomId = roomId
        self.isLive = isLive
        self.rating = rating
        self.level = level
        self.isSeniorMember = isSeniorMember
        self.officialVerifyType = officialVerifyType
    }
}

func formatCompactSearchCount(_ count: Int) -> String {
    if count >= 100_000_000 { return String(format: "%.1f亿", Double(count) / 100_000_000.0) }
    if count >= 10_000 { return String(format: "%.1f万", Double(count) / 10_000.0) }
    return String(count)
}

private let searchUiHtmlTagRegex = try! NSRegularExpression(pattern: "<.*?>")

func stripSearchMarkup(_ raw: String) -> String {
    let range = NSRange(raw.startIndex..<raw.endIndex, in: raw)
    let replaced = searchUiHtmlTagRegex.stringByReplacingMatches(in: raw, options: [], range: range, withTemplate: "")
    return replaced
        .replacingOccurrences(of: "&quot;", with: "\"")
        .replacingOccurrences(of: "&amp;", with: "&")
        .replacingOccurrences(of: "&lt;", with: "<")
        .replacingOccurrences(of: "&gt;", with: ">")
        .trimmingCharacters(in: .whitespacesAndNewlines)
}

struct SearchSuggestItemInput: Equatable {
    var type: SearchSuggestionKind = .keyword
    var keyword: String = ""
    var richTitle: String = ""
    var cover: String = ""
    var mid: Int64 = 0
    var fans: Int = 0
    var archives: Int = 0
    var rcmdReason: String = ""
    var roomId: Int64 = 0
    var showLiveIcon: Bool = false
    var level: Int = 0
    var isSeniorMember: Bool = false
    var officialVerifyType: Int = -1
    var seasonTypeName: String = ""
    var area: String = ""
    var styles: String = ""
    var label: String = ""
    var seasonId: Int64 = 0
    var rating: Double = 0
    var badges: [String] = []
    var isClockHistory: Bool = false
    var showFillBackArrow: Bool = false
}

func toSearchSuggestionUiModel(_ item: SearchSuggestItemInput) -> SearchSuggestionUiModel {
    let fallbackKeyword = item.keyword.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty ? stripSearchMarkup(item.richTitle) : item.keyword
    let richText = item.richTitle.isEmpty ? item.keyword : item.richTitle
    switch item.type {
    case .upDirect:
        var stats: [String] = []
        if item.fans > 0 { stats.append("\(formatCompactSearchCount(item.fans))粉丝") }
        if item.archives > 0 { stats.append("\(item.archives)稿件") }
        if stats.isEmpty && !item.rcmdReason.isEmpty { stats.append(item.rcmdReason) }
        let subtitle = stats.isEmpty ? nil : stats.joined(separator: " · ")
        return SearchSuggestionUiModel(keyword: fallbackKeyword, richText: richText, avatarUrl: item.cover.isEmpty ? nil : item.cover, uid: item.mid > 0 ? item.mid : nil, kind: .upDirect, subtitle: subtitle, badges: item.badges, roomId: item.roomId > 0 ? item.roomId : nil, isLive: item.showLiveIcon, level: item.level > 0 ? item.level : nil, isSeniorMember: item.isSeniorMember, officialVerifyType: item.officialVerifyType)
    case .pgcDirect:
        var parts: [String] = []
        for value in [item.seasonTypeName, item.area, item.styles, item.label] where !value.isEmpty && !parts.contains(value) { parts.append(value) }
        let subtitle = parts.isEmpty ? nil : parts.joined(separator: " · ")
        return SearchSuggestionUiModel(keyword: fallbackKeyword, richText: richText, avatarUrl: item.cover.isEmpty ? nil : item.cover, kind: .pgcDirect, subtitle: subtitle, badges: item.badges, seasonId: item.seasonId > 0 ? item.seasonId : nil, rating: item.rating > 0 ? item.rating : nil)
    default:
        return SearchSuggestionUiModel(keyword: fallbackKeyword, richText: richText, kind: .keyword, isHistory: item.isClockHistory, showFillBackArrow: true, subtitle: item.rcmdReason.isEmpty ? nil : item.rcmdReason, badges: item.badges)
    }
}

/// 将命中的本地搜索历史融入远端联想（保留 UP/番剧直达卡置顶，同词升级为时钟图标）。
func mergeLocalHistoryWithSuggestions(query: String, history: [String], remote: [SearchSuggestionUiModel], maxItems: Int = 15) -> [SearchSuggestionUiModel] {
    let trimmed = query.trimmingCharacters(in: .whitespacesAndNewlines)
    if trimmed.isEmpty { return Array(remote.prefix(maxItems)) }
    var matchedHistoryKeys: [String] = []
    var matchedLowerSeen = Set<String>()
    for raw in history {
        let keyword = raw.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !keyword.isEmpty, keyword.range(of: trimmed, options: .caseInsensitive) != nil else { continue }
        let lower = keyword.lowercased()
        guard matchedLowerSeen.insert(lower).inserted else { continue }
        matchedHistoryKeys.append(keyword)
        if matchedHistoryKeys.count == 3 { break }
    }
    let historyLowerSet = Set(matchedHistoryKeys.map { $0.lowercased() })
    let directCards = remote.filter { $0.kind == .upDirect || $0.kind == .pgcDirect }
    let remoteKeywords = remote.filter { $0.kind == .keyword || $0.kind == .followedUp }.map { item -> SearchSuggestionUiModel in
        var copy = item
        if item.kind == .keyword && historyLowerSet.contains(item.keyword.trimmingCharacters(in: .whitespacesAndNewlines).lowercased()) { copy.isHistory = true }
        return copy
    }
    let existingLower = Set(remoteKeywords.filter { $0.kind == .keyword }.map { $0.keyword.trimmingCharacters(in: .whitespacesAndNewlines).lowercased() })
    let localOnlyHistory = matchedHistoryKeys.filter { !existingLower.contains($0.lowercased()) }.map { keyword in
        SearchSuggestionUiModel(keyword: keyword, richText: keyword, kind: .keyword, isHistory: true, showFillBackArrow: true)
    }
    var seen = Set<String>()
    var result: [SearchSuggestionUiModel] = []
    for item in directCards + localOnlyHistory + remoteKeywords {
        let key = "\(item.kind.rawValue):\(item.uid ?? 0):\(item.seasonId ?? 0):\(item.keyword.trimmingCharacters(in: .whitespacesAndNewlines).lowercased())"
        if seen.insert(key).inserted { result.append(item) }
        if result.count >= maxItems { break }
    }
    return result
}

struct SearchSuggestTagInput: Equatable {
    var term: String = ""
    var value: String = ""
    var name: String = ""
}

func toSearchSuggestionUiModel(_ tag: SearchSuggestTagInput) -> SearchSuggestionUiModel {
    let trimmedTerm = tag.term.trimmingCharacters(in: .whitespacesAndNewlines)
    let trimmedValue = tag.value.trimmingCharacters(in: .whitespacesAndNewlines)
    let resolvedKeyword: String
    if !trimmedTerm.isEmpty { resolvedKeyword = tag.term }
    else if !trimmedValue.isEmpty { resolvedKeyword = tag.value }
    else { resolvedKeyword = stripSearchMarkup(tag.name) }
    let richText = tag.name.isEmpty ? resolvedKeyword : tag.name
    return SearchSuggestionUiModel(keyword: resolvedKeyword, richText: richText)
}