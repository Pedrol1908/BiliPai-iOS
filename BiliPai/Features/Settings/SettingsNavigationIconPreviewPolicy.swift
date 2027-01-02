import Foundation

/// 上游 settings/screen/SettingsNavigationIconPreviewPolicy.kt 的 Swift 对照：底部/顶部分区导航图标的角色与 Material/Phosphor/Miuix 资源名映射。
enum SettingsNavigationTabRole: String, CaseIterable, Equatable {
    case home, dynamic, story, history, listenVideo, profile, favorite, favoriteSubscribed, live, watchLater, settings, plugins, follow, popular, anime, game, partition, knowledge, tech, subscriptions
}

func resolveSettingsNavigationTabRole(_ tabId: String) -> SettingsNavigationTabRole {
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

/// 返回 Material Symbols 资源名（未带模块前缀，便于按现有资源命名规则解析）。
func resolveSettingsNavigationPreviewMaterialSymbolResource(_ tabId: String, selected: Bool = false) -> String {
    switch resolveSettingsNavigationTabRole(tabId) {
    case .home: return selected ? "ms_home_fill_24" : "ms_home_24"
    case .dynamic: return selected ? "ms_notifications_fill_24" : "ms_notifications_none_24"
    case .story: return selected ? "ms_play_circle_fill_24" : "ms_play_circle_outline_24"
    case .history: return selected ? "ms_history_fill_24" : "ms_history_24"
    case .listenVideo: return selected ? "ms_library_music_fill_24" : "ms_library_music_24"
    case .profile, .follow: return selected ? "ms_person_fill_24" : "ms_person_24"
    case .favorite, .anime: return selected ? "ms_collections_bookmark_fill_24" : "ms_collections_bookmark_24"
    case .favoriteSubscribed: return "ph_bookmarks_24"
    case .live: return selected ? "ms_live_tv_fill_24" : "ms_live_tv_24"
    case .watchLater: return selected ? "ms_watch_later_fill_24" : "ms_watch_later_24"
    case .settings: return selected ? "ms_settings_fill_24" : "ms_settings_24"
    case .plugins: return selected ? "ms_extension_fill_24" : "ms_extension_24"
    case .popular: return selected ? "ms_trending_up_fill_24" : "ms_trending_up_24"
    case .game: return selected ? "ms_sports_esports_fill_24" : "ms_sports_esports_24"
    case .partition: return selected ? "ms_grid_view_fill_24" : "ms_grid_view_24"
    case .knowledge: return selected ? "ms_lightbulb_fill_24" : "ms_lightbulb_24"
    case .tech: return selected ? "ms_smart_toy_fill_24" : "ms_smart_toy_24"
    case .subscriptions: return "ms_rss_feed_24"
    }
}

func resolveSettingsNavigationPreviewPhosphorResource(_ tabId: String, selected: Bool = false) -> String {
    let suffix = selected ? "_fill_24" : "_24"
    switch resolveSettingsNavigationTabRole(tabId) {
    case .home: return "ph_house" + suffix
    case .dynamic: return "ph_chat_circle" + suffix
    case .story, .anime: return "ph_play_circle" + suffix
    case .history: return "ph_clock_counter_clockwise" + suffix
    case .listenVideo: return "ph_music_notes" + suffix
    case .profile, .follow: return "ph_user_circle" + suffix
    case .favorite: return "ph_star" + suffix
    case .favoriteSubscribed: return "ph_bookmarks" + suffix
    case .live: return "ph_broadcast" + suffix
    case .watchLater: return "ph_clock" + suffix
    case .settings: return "ph_gear" + suffix
    case .plugins: return "ph_puzzle_piece" + suffix
    case .popular: return "ph_trend_up" + suffix
    case .game: return "ph_game_controller" + suffix
    case .partition: return "ph_squares_four" + suffix
    case .knowledge: return "ph_lightbulb" + suffix
    case .tech: return "ph_cpu" + suffix
    case .subscriptions: return "ph_rss" + suffix
    }
}

func resolveSettingsNavigationPreviewBottomNavTabId(tabId: String) -> String? {
    switch resolveSettingsNavigationTabRole(tabId) {
    case .home: return "HOME"
    case .dynamic: return "DYNAMIC"
    case .story: return "STORY"
    case .history: return "HISTORY"
    case .listenVideo: return "LISTEN_VIDEO"
    case .profile: return "PROFILE"
    case .favorite: return "FAVORITE"
    case .favoriteSubscribed: return "FAVORITE_SUBSCRIBED"
    case .subscriptions: return "SUBSCRIPTIONS"
    case .live: return "LIVE"
    case .watchLater: return "WATCHLATER"
    case .settings: return "SETTINGS"
    case .plugins: return "PLUGINS"
    default: return nil
    }
}