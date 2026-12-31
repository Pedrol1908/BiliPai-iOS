import Foundation

/// 上游 BangumiUiPolicy.kt 的 Swift 对照：番剧字号/播放器内边距/全屏与方向/分集分页窗口与顺序映射。
enum BangumiAppOrientationPolicy: Equatable {
    case auto, lockLandscape, followSystem
}

let BANGUMI_SCREEN_ORIENTATION_PORTRAIT = 1
let BANGUMI_SCREEN_ORIENTATION_SENSOR_LANDSCAPE = 6
let BANGUMI_SCREEN_ORIENTATION_UNSPECIFIED = -1

struct BangumiEpisodePreviewWindow: Equatable {
    let startIndex: Int
    let endExclusive: Int
}

enum BangumiUiPolicy {
    static func resolveBangumiNavigationTitleFontSizeSp(screenWidthDp: Int) -> Float {
        screenWidthDp >= 380 ? 22 : 20
    }

    static func resolveBangumiTypeTabFontSizeSp(screenWidthDp: Int) -> Float {
        screenWidthDp >= 380 ? 16 : 14
    }

    static func resolveBangumiPlayerTopControlsPaddingTopDp(isFullscreen: Bool, statusBarsInsetDp: Float) -> Float { 8 }
    static func resolveBangumiDanmakuTopInsetDp(isFullscreen: Bool, statusBarsInsetDp: Float) -> Float { isFullscreen ? 0 : 52 }
    static func resolveBangumiPortraitPlayerContainerTopPaddingDp(statusBarsInsetDp: Float) -> Float { statusBarsInsetDp.isFinite ? max(statusBarsInsetDp, 0) : 0 }

    static func resolveBangumiFullscreen(isLandscape: Bool, isTablet: Bool, usesInWindowFullscreen: Bool, userRequestedFullscreen: Bool) -> Bool {
        if isTablet || usesInWindowFullscreen { return userRequestedFullscreen }
        return isLandscape
    }

    static func resolveBangumiToggleOrientationTarget(isFullscreen: Bool, isTablet: Bool, usesInWindowFullscreen: Bool, isInMultiWindowMode: Bool = false, appOrientationPolicy: BangumiAppOrientationPolicy = .auto) -> Int? {
        if usesInWindowFullscreen || (isTablet && isInMultiWindowMode) { return nil }
        if isFullscreen {
            if appOrientationPolicy == .lockLandscape { return BANGUMI_SCREEN_ORIENTATION_SENSOR_LANDSCAPE }
            if isTablet || appOrientationPolicy == .followSystem { return BANGUMI_SCREEN_ORIENTATION_UNSPECIFIED }
            return BANGUMI_SCREEN_ORIENTATION_PORTRAIT
        }
        return BANGUMI_SCREEN_ORIENTATION_SENSOR_LANDSCAPE
    }

    static func resolveBangumiEpisodePageCount(episodeCount: Int, episodesPerPage: Int) -> Int {
        if episodeCount <= 0 || episodesPerPage <= 0 { return 0 }
        return (episodeCount + episodesPerPage - 1) / episodesPerPage
    }

    static func resolveBangumiEpisodePageLabel(episodeCount: Int, page: Int, episodesPerPage: Int, descending: Bool) -> String {
        let pageCount = resolveBangumiEpisodePageCount(episodeCount: episodeCount, episodesPerPage: episodesPerPage)
        if pageCount == 0 { return "" }
        let safePage = min(max(page, 0), pageCount - 1)
        if descending {
            let high = episodeCount - safePage * episodesPerPage
            let low = max(1, high - episodesPerPage + 1)
            return String(high) + "-" + String(low)
        }
        let low = safePage * episodesPerPage + 1
        let high = min(episodeCount, low + episodesPerPage - 1)
        return String(low) + "-" + String(high)
    }

    static func orderBangumiEpisodes<T>(_ episodes: [T], descending: Bool) -> [T] {
        descending ? episodes.reversed() : episodes
    }

    static func resolveBangumiEpisodePageForOrder(episodeCount: Int, sourceIndex: Int, episodesPerPage: Int, descending: Bool) -> Int {
        if episodeCount <= 0 || episodesPerPage <= 0 || sourceIndex < 0 || sourceIndex >= episodeCount { return 0 }
        let orderedIndex = descending ? episodeCount - 1 - sourceIndex : sourceIndex
        return orderedIndex / episodesPerPage
    }
}