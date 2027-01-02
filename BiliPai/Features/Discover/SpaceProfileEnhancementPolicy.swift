import Foundation

/// 上游 space/SpaceProfileEnhancementPolicy.kt 的 Swift 对照：空间主/投稿/次级 Tab 结构、内容状态壳与次级切换项生成。
enum SpaceMainTab: String, CaseIterable, Equatable {
    case home = "HOME", dynamic = "DYNAMIC", contribution = "CONTRIBUTION", favorite = "FAVORITE", bangumi = "BANGUMI", collections = "COLLECTIONS", cheese = "CHEESE", shop = "SHOP"
}

struct SpaceMainTabItem: Equatable {
    var tab: SpaceMainTab
    var title: String
}

struct SpaceContributionTab: Equatable {
    var id: String
    var title: String
    var subTab: String
    var param: String
    var seasonId: Int64 = 0
    var seriesId: Int64 = 0
    var filters: [String] = []
}

struct SpaceTabContentState: Equatable {
    var isLoading: Bool = false
    var error: String? = nil
    var hasLoaded: Bool = false
}

struct SpaceTabShellState: Equatable {
    var selectedTab: SpaceMainTab
    var tabStates: [SpaceMainTab: SpaceTabContentState]

    func updatingTab(_ tab: SpaceMainTab, transform: (SpaceTabContentState) -> SpaceTabContentState) -> SpaceTabShellState {
        var copy = self
        copy.tabStates[tab] = transform(tabStates[tab] ?? SpaceTabContentState())
        return copy
    }

    func selectingTab(_ tab: SpaceMainTab) -> SpaceTabShellState {
        if tab == selectedTab { return self }
        var copy = self; copy.selectedTab = tab; return copy
    }
}

struct SpaceHeaderState: Equatable {
    var userName: String = ""
    var userMid: Int64 = 0
    var notice: String = ""
    var createdFavoriteTitles: [String] = []
    var collectedFavoriteTitles: [String] = []
}

func buildDefaultSpaceMainTabs() -> [SpaceMainTabItem] {
    [SpaceMainTabItem(tab: .home, title: "主页"), SpaceMainTabItem(tab: .dynamic, title: "动态"), SpaceMainTabItem(tab: .contribution, title: "投稿")]
}

func resolveSpacePrimaryTab(selectedTab: SpaceMainTab) -> SpaceMainTab {
    switch selectedTab {
    case .favorite, .bangumi, .collections: return .contribution
    default: return selectedTab
    }
}

func shouldShowSpaceSecondarySwitch(selectedTab: SpaceMainTab) -> Bool {
    selectedTab == .contribution || selectedTab == .favorite || selectedTab == .bangumi || selectedTab == .collections
}

struct SpaceSecondarySwitchItem: Equatable {
    var id: String
    var title: String
    var targetTab: SpaceMainTab
    var contributionTabId: String? = nil
}

let SPACE_SECONDARY_COLLECTIONS_ID = "library_collections"
let SPACE_SECONDARY_FAVORITE_ID = "library_favorite"
let SPACE_SECONDARY_BANGUMI_ID = "library_bangumi"
let SPACE_SECONDARY_CHEESE_ID = "library_cheese"

func resolveSpaceSecondarySwitchItems(contributionTabs: [SpaceContributionTab], hasCheese: Bool = false, cheeseTitle: String = "课堂") -> [SpaceSecondarySwitchItem] {
    var items: [SpaceSecondarySwitchItem] = contributionTabs.map { tab in
        SpaceSecondarySwitchItem(id: tab.id, title: tab.title, targetTab: .contribution, contributionTabId: tab.id)
    }
    if !items.contains(where: { $0.targetTab == .collections }) {
        items.append(SpaceSecondarySwitchItem(id: SPACE_SECONDARY_COLLECTIONS_ID, title: "合集", targetTab: .collections))
    }
    items.append(SpaceSecondarySwitchItem(id: SPACE_SECONDARY_FAVORITE_ID, title: "收藏", targetTab: .favorite))
    items.append(SpaceSecondarySwitchItem(id: SPACE_SECONDARY_BANGUMI_ID, title: "追番", targetTab: .bangumi))
    if hasCheese {
        items.append(SpaceSecondarySwitchItem(id: SPACE_SECONDARY_CHEESE_ID, title: cheeseTitle.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty ? "课堂" : cheeseTitle, targetTab: .cheese))
    }
    return items
}

func resolveSelectedSpaceSecondarySwitchId(selectedTab: SpaceMainTab, selectedContributionTabId: String) -> String {
    switch selectedTab {
    case .favorite: return SPACE_SECONDARY_FAVORITE_ID
    case .bangumi: return SPACE_SECONDARY_BANGUMI_ID
    case .collections: return SPACE_SECONDARY_COLLECTIONS_ID
    case .cheese: return SPACE_SECONDARY_CHEESE_ID
    case .contribution: return selectedContributionTabId
    default: return selectedContributionTabId
    }
}

/// 选中次级 Tab 对应的主分类；未命中贡献 Tab 时回退投稿。
func resolveSecondarySwitchSelectedTab(itemId: String, items: [SpaceSecondarySwitchItem], contributionTabs: [SpaceContributionTab]) -> SpaceMainTab {
    if let item = items.first(where: { $0.id == itemId }) { return item.targetTab }
    if contributionTabs.contains(where: { $0.id == itemId }) { return .contribution }
    return .contribution
}