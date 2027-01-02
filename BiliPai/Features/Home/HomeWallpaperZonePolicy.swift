import Foundation

/// 上游 home/HomeGlassVisualPolicy.kt 的 Swift 对照：全局壁纸路由域（main_host 回退 tab 路由、4 类路由集合、HOME_ONLY/BROWSING/GLOBAL 渲染范围、动态壁纸低预算半衰下限 10dp 与根媒体保留）。
let HOME_WALLPAPER_MAIN_HOST_ROUTE = "main_host"
let DYNAMIC_WALLPAPER_LOW_BUDGET_MIN_BLUR_DP: Float = 10

enum WallpaperPageZoneSpec: String, Equatable { case home = "HOME", browsing = "BROWSING", detail = "DETAIL", ownedHeader = "OWNED_HEADER", excluded = "EXCLUDED" }

let WALLPAPER_BROWSING_ROUTE_NAMES: Set<String> = [
    "dynamic", "subscriptions", "search", "search_trending", "topic", "history", "history_search",
    "personal_recap", "personal_recap_ups", "favorite", "favorite_subscribed", "favorite_search",
    "liked_videos", "watch_later", "watch_later_search", "following", "fans", "download_list",
    "live_list", "live_search", "live_area", "live_area_detail", "live_following", "live_match", "match_info",
    "inbox", "message", "chat", "partition", "category", "bangumi", "weekly_series",
    "season_series_detail", "space_web_videos", "upower_rank", "member_guard", "js_plugin"
]
let WALLPAPER_DETAIL_ROUTE_NAMES: Set<String> = [
    "article", "article_collection", "dynamic_detail", "comment_detail", "bangumi_review", "bgm_detail", "music", "account_ledger", "aicu"
]
let WALLPAPER_OWNED_HEADER_ROUTE_NAMES: Set<String> = ["profile", "space"]

func normalizeHomeWallpaperRoute(_ route: String?) -> String? {
    guard let route = route?.trimmingCharacters(in: .whitespacesAndNewlines), !route.isEmpty else { return nil }
    return String(route.split(separator: "?", maxSplits: 1, omittingEmptySubsequences: false).first ?? "")
}

func resolveGlobalHomeWallpaperRouteSpec(currentRoute: String?, mainHostTabRoute: String?) -> String? {
    let normalized = normalizeHomeWallpaperRoute(currentRoute)
    if normalized == HOME_WALLPAPER_MAIN_HOST_ROUTE {
        if let tab = normalizeHomeWallpaperRoute(mainHostTabRoute), !tab.isEmpty { return tab }
    }
    return normalized
}

func resolveWallpaperPageZoneSpec(currentRoute: String?, mainHostTabRoute: String? = nil) -> WallpaperPageZoneSpec {
    guard let route = resolveGlobalHomeWallpaperRouteSpec(currentRoute: currentRoute, mainHostTabRoute: mainHostTabRoute) else { return .excluded }
    if route == "bangumi/play" || route.hasPrefix("bangumi/play/") { return .excluded }
    if route.hasPrefix("bangumi/") { return .detail }
    let head = String(route.split(separator: "/", maxSplits: 1, omittingEmptySubsequences: false).first ?? "")
    if head == "home" { return .home }
    if WALLPAPER_BROWSING_ROUTE_NAMES.contains(head) { return .browsing }
    if WALLPAPER_DETAIL_ROUTE_NAMES.contains(head) { return .detail }
    if WALLPAPER_OWNED_HEADER_ROUTE_NAMES.contains(head) { return .ownedHeader }
    return .excluded
}

func shouldRenderGlobalHomeWallpaperForZoneSpec(effectScope: String, zone: WallpaperPageZoneSpec) -> Bool {
    switch effectScope {
    case "HOME_ONLY": return false
    case "BROWSING": return zone == .home || zone == .browsing
    case "GLOBAL": return zone == .home || zone == .browsing || zone == .detail
    default: return false
    }
}

func resolveEffectiveHomeWallpaperBlurRadiusDp(requestedBlurRadiusDp: Float, isStaticWallpaper: Bool, lowBlurBudgetForced: Bool) -> Float {
    if !requestedBlurRadiusDp.isFinite || requestedBlurRadiusDp <= 0 { return 0 }
    if isStaticWallpaper || !lowBlurBudgetForced { return requestedBlurRadiusDp }
    return min(max(requestedBlurRadiusDp * 0.5, DYNAMIC_WALLPAPER_LOW_BUDGET_MIN_BLUR_DP), requestedBlurRadiusDp)
}

func shouldRenderRootHomeWallpaperMediaSpec(globalWallpaperEnabled: Bool, isStaticWallpaper: Bool, activeRouteUsesWallpaper: Bool) -> Bool {
    globalWallpaperEnabled && (isStaticWallpaper || activeRouteUsesWallpaper)
}

func shouldApplyVideoCardDepthToGlobalHomeWallpaper(wallpaperVisible: Bool, phase: String) -> Bool { false }