import Foundation

/// 上游 home/components/HomeNavigationIconPolicy.kt 的 Swift 对照：首页底栏/侧栏/顶部分区导航图标角色、来源与资源名解析。
enum HomeNavigationIconRole: String, CaseIterable, Equatable {
    case home, dynamic, story, history, listenVideo, profile, favorite, favoriteSubscribed, live, watchLater, settings, plugins, follow, popular, anime, game, partition, knowledge, tech, subscriptions
}

enum HomeNavigationIconSource: String, Equatable {
    case miuix = "MIUIX"
}

func resolveHomeNavigationIconRole(_ tabId: String) -> HomeNavigationIconRole {
    switch tabId.trimmingCharacters(in: .whitespacesAndNewlines).uppercased() {
    case "HOME", "RECOMMEND": return .home
    case "DYNAMIC": return .dynamic
    case "STORY": return .story
    case "HISTORY": return .history
    case "LISTEN_VIDEO": return .listenVideo
    case "PROFILE": return .profile
    case "FAVORITE": return .favorite
    case "FAVORITE_SUBSCRIBED": return .favoriteSubscribed
    case "LIVE": return .live
    case "WATCHLATER", "WATCH_LATER": return .watchLater
    case "SETTINGS": return .settings
    case "PLUGINS": return .plugins
    case "FOLLOW": return .follow
    case "POPULAR": return .popular
    case "ANIME": return .anime
    case "GAME": return .game
    case "PARTITION": return .partition
    case "KNOWLEDGE": return .knowledge
    case "TECH": return .tech
    case "SUBSCRIPTIONS": return .subscriptions
    default: return .home
    }
}

func resolveMiuixPreferredHomeNavigationIconSource(tabId: String) -> HomeNavigationIconSource {
    _ = resolveHomeNavigationIconRole(tabId)
    return .miuix
}

/// Miuix 图标符号名（供资源映射层解析为 ImageVector）。
func resolveMiuixHomeNavigationSymbolName(role: HomeNavigationIconRole, selected: Bool) -> String {
    let base: String
    switch role {
    case .home: base = "home"
    case .dynamic: base = "community"
    case .story: base = "play"
    case .history: base = "stopwatch"
    case .listenVideo: base = "music"
    case .profile: base = "contactsCircle"
    case .favorite: base = "favorites"
    case .favoriteSubscribed: base = "folder"
    case .live: base = "recording"
    case .watchLater: base = "tasks"
    case .settings: base = "settings"
    case .plugins: base = "gridView"
    case .follow: base = "contacts"
    case .popular: base = "topDownloads"
    case .anime: base = "play"
    case .game: base = "store"
    case .partition: base = "notes"
    case .knowledge: base = "theme"
    case .tech: base = "notes"
    case .subscriptions: base = "gridView"
    }
    return selected ? base + "Fill" : base
}

func resolvePhosphorHomeNavigationResourceName(role: HomeNavigationIconRole, selected: Bool) -> String {
    let suffix = selected ? "_fill_24" : "_24"
    switch role {
    case .home: return "ph_house" + suffix
    case .dynamic: return "ph_chat_circle" + suffix
    case .story, .anime: return "ph_play_circle" + suffix
    case .history: return "ph_clock_counter_clockwise" + suffix
    case .listenVideo: return "ph_music_notes" + suffix
    case .profile: return "ph_user_circle" + suffix
    case .favorite: return "ph_star" + suffix
    case .favoriteSubscribed: return "ph_bookmarks" + suffix
    case .live: return "ph_broadcast" + suffix
    case .watchLater: return "ph_clock" + suffix
    case .settings: return "ph_gear" + suffix
    case .plugins: return "ph_puzzle_piece" + suffix
    case .follow: return "ph_users" + suffix
    case .popular: return "ph_fire" + suffix
    case .game: return "ph_game_controller" + suffix
    case .partition: return "ph_squares_four" + suffix
    case .knowledge: return "ph_lightbulb" + suffix
    case .tech: return "ph_cpu" + suffix
    case .subscriptions: return "ph_rss" + suffix
    }
}

/// 返回底部导航项 tabId → 资源名（选中/未选中）。
func resolveHomeNavigationIconResourceName(tabId: String, selected: Bool = false) -> String {
    resolvePhosphorHomeNavigationResourceName(role: resolveHomeNavigationIconRole(tabId), selected: selected)
}

func resolveHomeNavigationBottomTabId(_ item: String) -> String? {
    switch item.trimmingCharacters(in: .whitespacesAndNewlines).uppercased() {
    case "HOME": return "HOME"
    case "DYNAMIC": return "DYNAMIC"
    case "STORY": return "STORY"
    case "HISTORY": return "HISTORY"
    case "LISTEN_VIDEO": return "LISTEN_VIDEO"
    case "PROFILE": return "PROFILE"
    case "FAVORITE": return "FAVORITE"
    case "FAVORITE_SUBSCRIBED": return "FAVORITE_SUBSCRIBED"
    case "SUBSCRIPTIONS": return "SUBSCRIPTIONS"
    case "LIVE": return "LIVE"
    case "WATCHLATER", "WATCH_LATER": return "WATCHLATER"
    case "SETTINGS": return "SETTINGS"
    case "PLUGINS": return "PLUGINS"
    default: return nil
    }
}