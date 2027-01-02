import Foundation

/// 上游 video/ui/overlay/VideoPlayerOverlayContracts.kt 的 Swift 对照：播放器浮层契约默认值（字幕原生获取与已知标记、选集默认第 0 页与顺序播放、互动/画质选项容器）。
struct PlayerOverlaySubtitleStateSpec: Equatable {
    var subtitleEnabled: Bool = false
    var acquireNativeSubtitles: Bool = false
    var nativeSubtitleTracksKnown: Bool = false
    var nativeSubtitleAcquisitionActive: Bool = true
    var trackCount: Int = 0
}

struct PlayerOverlayPlaylistStateSpec: Equatable {
    var pageCount: Int = 0
    var currentPageIndex: Int = 0
    var relatedVideoCount: Int = 0
    var hasUgcSeason: Bool = false
    var hasExternalPlaylist: Bool = false
    var currentPlayMode: String = "SEQUENTIAL"
}

func resolvePlayerOverlayPlaylistStateSpec(pageCount: Int, currentPageIndex: Int, relatedVideoCount: Int, hasUgcSeason: Bool, hasExternalPlaylist: Bool, currentPlayMode: String?) -> PlayerOverlayPlaylistStateSpec {
    let count = max(pageCount, 0)
    let index = count > 0 ? min(max(currentPageIndex, 0), count - 1) : 0
    return PlayerOverlayPlaylistStateSpec(pageCount: count, currentPageIndex: index, relatedVideoCount: max(relatedVideoCount, 0), hasUgcSeason: hasUgcSeason, hasExternalPlaylist: hasExternalPlaylist, currentPlayMode: currentPlayMode ?? "SEQUENTIAL")
}

func resolvePlayerOverlaySubtitleStateSpec(trackCount: Int, subtitleEnabled: Bool, acquireNativeSubtitles: Bool, nativeSubtitleTracksKnown: Bool, nativeSubtitleAcquisitionActive: Bool) -> PlayerOverlaySubtitleStateSpec {
    PlayerOverlaySubtitleStateSpec(subtitleEnabled: subtitleEnabled, acquireNativeSubtitles: acquireNativeSubtitles, nativeSubtitleTracksKnown: nativeSubtitleTracksKnown, nativeSubtitleAcquisitionActive: nativeSubtitleAcquisitionActive && !nativeSubtitleTracksKnown, trackCount: max(trackCount, 0))
}

struct PlayerQualityOptionsSpec: Equatable { var qualityCount: Int; var selectedQualityId: Int }