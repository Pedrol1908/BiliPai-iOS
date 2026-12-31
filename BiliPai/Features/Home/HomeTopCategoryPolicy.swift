import Foundation

/// 上游 HomeTopCategoryPolicy.kt 的 Swift 对照：首页顶栏标签数量上限/默认与自定义排序/订阅入口与键/文案。
let COMPACT_HOME_TOP_TAB_LIMIT = 5
let HOME_TOP_PARTITION_TAB_ID = "PARTITION"
let HOME_TOP_SUBSCRIPTION_TAB_ID = "SUBSCRIPTIONS"

extension HomePagerTabEntry {
    var id: String {
        switch self {
        case .partition: return HOME_TOP_PARTITION_TAB_ID
        case .subscriptions: return HOME_TOP_SUBSCRIPTION_TAB_ID
        case .category(let category): return category.rawValue.uppercased()
        }
    }
}

extension HomeCategory {
    var label: String {
        switch self {
        case .recommend: return "推荐"
        case .follow: return "关注"
        case .popular: return "热门"
        case .anime: return "番剧"
        case .live: return "直播"
        case .game: return "游戏"
        case .knowledge: return "知识"
        case .tech: return "科技"
        case .other: return "其他"
        }
    }
}

private let legacyDefaultHomeTopTabIds: Set<String> = ["RECOMMEND", "FOLLOW", "POPULAR", "LIVE", "GAME"]
private let defaultHomeTopCategories: [HomeCategory] = [.recommend, .follow, .popular, .live, .game]
private let homeTopCustomizableCategories: [HomeCategory] = [.recommend, .follow, .popular, .live, .anime, .game, .knowledge, .tech]
private let defaultHomeTopEntries: [HomePagerTabEntry] = defaultHomeTopCategories.map { .category($0) }

enum HomeTopCategoryPolicy {
    static func resolveHomeTopTabLimit(widthClass: WindowWidthSizeClass, availableTabCount: Int) -> Int {
        widthClass == .compact ? min(availableTabCount, COMPACT_HOME_TOP_TAB_LIMIT) : availableTabCount
    }

    static func resolveHomeTopTabId(category: HomeCategory) -> String { category.rawValue.uppercased() }

    private static func resolveHomeTopCategoryById(_ id: String) -> HomeCategory? {
        let normalized = id.trimmingCharacters(in: .whitespacesAndNewlines).uppercased()
        guard let category = HomeCategory.allCases.first(where: { $0.rawValue.uppercased() == normalized }) else { return nil }
        return homeTopCustomizableCategories.contains(category) ? category : nil
    }

    private static func resolveHomeTopEntryById(_ id: String) -> HomePagerTabEntry? {
        let normalized = id.trimmingCharacters(in: .whitespacesAndNewlines).uppercased()
        if normalized == HOME_TOP_PARTITION_TAB_ID { return .partition }
        if normalized == HOME_TOP_SUBSCRIPTION_TAB_ID { return .subscriptions }
        return resolveHomeTopCategoryById(normalized).map { .category($0) }
    }

    static func resolveDefaultHomeTopTabIds() -> [String] { defaultHomeTopEntries.map { $0.id } }

    static func resolveHomeTopTabEntries(customOrderIds: [String]? = nil, visibleIds: Set<String>? = nil) -> [HomePagerTabEntry] {
        if customOrderIds == nil && visibleIds == nil { return defaultHomeTopEntries }
        let normalizedVisibleIds = Set((visibleIds ?? []).map { $0.trimmingCharacters(in: .whitespacesAndNewlines).uppercased() }.filter { !$0.isEmpty })
        let resolvedVisible = Set(normalizedVisibleIds.compactMap(resolveHomeTopEntryById))
        let effectiveVisible = resolvedVisible.isEmpty ? Set(defaultHomeTopEntries) : resolvedVisible
        let normalizedOrderIds = (customOrderIds ?? []).map { $0.trimmingCharacters(in: .whitespacesAndNewlines).uppercased() }.filter { !$0.isEmpty }
        let resolvedOrder = normalizedOrderIds.compactMap(resolveHomeTopEntryById)
        let customizableEntries = homeTopCustomizableCategories.map { HomePagerTabEntry.category($0) } + [.partition, .subscriptions]
        var ordered: [HomePagerTabEntry] = []
        var seen = Set<String>()
        for entry in resolvedOrder where effectiveVisible.contains(entry) { if seen.insert(entry.id).inserted { ordered.append(entry) } }
        for entry in defaultHomeTopEntries where effectiveVisible.contains(entry) { if seen.insert(entry.id).inserted { ordered.append(entry) } }
        for entry in customizableEntries where effectiveVisible.contains(entry) { if seen.insert(entry.id).inserted { ordered.append(entry) } }
        return ordered.isEmpty ? defaultHomeTopEntries : ordered
    }

    static func ensureSubscriptionHomeTab(entries: [HomePagerTabEntry], feedsEnabled: Bool, visibleIds: Set<String>?) -> [HomePagerTabEntry] {
        if !feedsEnabled { return entries.filter { $0 != .subscriptions } }
        let visible = visibleIds.map { Set($0.map { $0.trimmingCharacters(in: .whitespacesAndNewlines).uppercased() }.filter { !$0.isEmpty }) }
        let legacyDefault = visible == nil || visible == legacyDefaultHomeTopTabIds
        if let visible = visible, !legacyDefault, !visible.contains(HOME_TOP_SUBSCRIPTION_TAB_ID) { return entries.filter { $0 != .subscriptions } }
        if entries.contains(.subscriptions) { return entries }
        return entries + [.subscriptions]
    }

    static func resolveHomeTopTabsForWindow(customOrderIds: [String], visibleIds: Set<String>, subscriptionsEnabled: Bool, widthClass: WindowWidthSizeClass) -> [HomePagerTabEntry] {
        let configuredEntries = resolveHomeTopTabEntries(customOrderIds: customOrderIds, visibleIds: visibleIds)
        let tabs = ensureSubscriptionHomeTab(entries: configuredEntries, feedsEnabled: subscriptionsEnabled, visibleIds: visibleIds)
        let configuredTabLimit = resolveHomeTopTabLimit(widthClass: widthClass, availableTabCount: configuredEntries.count)
        let automaticSubscriptionCount = max(tabs.count - configuredEntries.count, 0)
        return Array(tabs.prefix(configuredTabLimit + automaticSubscriptionCount))
    }

    static func resolveHomeTopCategories(customOrderIds: [String]? = nil, visibleIds: Set<String>? = nil) -> [HomeCategory] {
        if customOrderIds == nil && visibleIds == nil { return defaultHomeTopCategories }
        let resolvedVisible = Set((visibleIds ?? []).compactMap(resolveHomeTopCategoryById))
        let effectiveVisible = resolvedVisible.isEmpty ? Set(defaultHomeTopCategories) : resolvedVisible
        let resolvedOrder = (customOrderIds ?? []).compactMap(resolveHomeTopCategoryById)
        var ordered: [HomeCategory] = []
        var seen = Set<HomeCategory>()
        for category in resolvedOrder where effectiveVisible.contains(category) { if seen.insert(category).inserted { ordered.append(category) } }
        for category in defaultHomeTopCategories where effectiveVisible.contains(category) { if seen.insert(category).inserted { ordered.append(category) } }
        for category in homeTopCustomizableCategories where effectiveVisible.contains(category) { if seen.insert(category).inserted { ordered.append(category) } }
        return ordered.isEmpty ? defaultHomeTopCategories : ordered
    }

    static func resolveHomeTopTabIndex(category: HomeCategory, topCategories: [HomeCategory] = resolveHomeTopCategories()) -> Int {
        topCategories.firstIndex(of: category) ?? 0
    }

    static func resolveHomeCategoryForTopTab(index: Int, topCategories: [HomeCategory] = resolveHomeTopCategories()) -> HomeCategory {
        let safe = topCategories.isEmpty ? defaultHomeTopCategories : topCategories
        return safe.indices.contains(index) ? safe[index] : safe[0]
    }

    static func resolveHomeTopCategoryOrNull(topCategories: [HomeCategory], index: Int) -> HomeCategory? {
        topCategories.indices.contains(index) ? topCategories[index] : nil
    }

    static func resolveHomeTopCategoryKey(topCategories: [HomeCategory], index: Int) -> Int {
        guard let category = resolveHomeTopCategoryOrNull(topCategories: topCategories, index: index), let ordinal = HomeCategory.allCases.firstIndex(of: category) else { return index }
        return ordinal
    }

    static func resolveHomeTopTabEntryOrNull(entries: [HomePagerTabEntry], index: Int) -> HomePagerTabEntry? {
        entries.indices.contains(index) ? entries[index] : nil
    }

    static func resolveHomeTopTabEntryKey(entries: [HomePagerTabEntry], index: Int) -> String {
        resolveHomeTopTabEntryOrNull(entries: entries, index: index)?.id ?? "missing_home_tab_" + String(index)
    }

    static func resolveHomeTopTabEntryLabel(entry: HomePagerTabEntry) -> String {
        switch entry {
        case .category(let category): return category.label
        case .partition: return "分区"
        case .subscriptions: return "订阅"
        }
    }
}