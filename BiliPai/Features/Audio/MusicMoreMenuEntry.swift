import Foundation

/// 上游 MusicMoreMenuEntry.kt 的 Swift 对照：音乐播放器更多菜单分组/条目/界面风格支持判定与自定义排序分组。
enum MusicMoreMenuGroup: String, CaseIterable, Equatable {
    case playback, appearance, tools
    var title: String { switch self { case .playback: return "播放控制"; case .appearance: return "外观样式"; case .tools: return "工具" } }
}

enum MusicPlayerUiStyle: Equatable { case album, podcast }

struct MusicMoreMenuSection: Equatable {
    let group: MusicMoreMenuGroup?
    let entries: [MusicMoreMenuEntry]
}

enum MusicMoreMenuEntry: String, CaseIterable, Equatable {
    case speed, sleepTimer, audioQuality, abLoop, queue, collection, history, videoMode, miniPlayer
    case playerUiStyle, podcastVideoPreview, podcastCardSubtitleOverlay, coverStyle, coverMotion, lyricsStyle, themeColor, titleCollapse, layoutAuto, layoutSplit, layoutTabletop
    case lyricsSearch, subtitleSettings, favorite, blacklistCurrent, download, share, importPlaylist, pip, nearbyHandoff, orientation

    var id: String {
        switch self {
        case .speed: return "speed"; case .sleepTimer: return "sleep_timer"; case .audioQuality: return "audio_quality"; case .abLoop: return "ab_loop"; case .queue: return "queue"; case .collection: return "collection"; case .history: return "history"; case .videoMode: return "video_mode"; case .miniPlayer: return "mini_player"
        case .playerUiStyle: return "player_ui_style"; case .podcastVideoPreview: return "podcast_video_preview"; case .podcastCardSubtitleOverlay: return "podcast_card_subtitle_overlay"; case .coverStyle: return "cover_style"; case .coverMotion: return "cover_motion"; case .lyricsStyle: return "lyrics_style"; case .themeColor: return "theme_color"; case .titleCollapse: return "title_collapse"; case .layoutAuto: return "layout_auto"; case .layoutSplit: return "layout_split"; case .layoutTabletop: return "layout_tabletop"
        case .lyricsSearch: return "lyrics_search"; case .subtitleSettings: return "subtitle_settings"; case .favorite: return "favorite"; case .blacklistCurrent: return "blacklist_current"; case .download: return "download"; case .share: return "share"; case .importPlaylist: return "import_playlist"; case .pip: return "pip"; case .nearbyHandoff: return "nearby_handoff"; case .orientation: return "orientation"
        }
    }

    var title: String {
        switch self {
        case .speed: return "播放倍速"; case .sleepTimer: return "定时关闭"; case .audioQuality: return "选择音质"; case .abLoop: return "A-B 区间循环"; case .queue: return "3D 唱片架 / 播放队列"; case .collection: return "选集 / 合集"; case .history: return "最近播放"; case .videoMode: return "返回视频"; case .miniPlayer: return "小窗播放"
        case .playerUiStyle: return "听视频界面"; case .podcastVideoPreview: return "播客卡片画面"; case .podcastCardSubtitleOverlay: return "画面字幕浮层"; case .coverStyle: return "切换封面"; case .coverMotion: return "封面律动"; case .lyricsStyle: return "歌词界面"; case .themeColor: return "背景主题色"; case .titleCollapse: return "折叠标题"
        case .layoutAuto: return resolveMusicPlayerLayoutPreferenceLabel(.auto); case .layoutSplit: return resolveMusicPlayerLayoutPreferenceLabel(.split); case .layoutTabletop: return resolveMusicPlayerLayoutPreferenceLabel(.tabletop)
        case .lyricsSearch: return "搜索歌词"; case .subtitleSettings: return "字幕 / 歌词设置"; case .favorite: return "收藏"; case .blacklistCurrent: return "加入听视频黑名单"; case .download: return "缓存音频"; case .share: return "分享"; case .importPlaylist: return "导入歌单"; case .pip: return "画中画"; case .nearbyHandoff: return "设备接力"; case .orientation: return "切换横竖屏"
        }
    }

    var group: MusicMoreMenuGroup {
        switch self {
        case .speed, .sleepTimer, .audioQuality, .abLoop, .queue, .collection, .history, .videoMode, .miniPlayer: return .playback
        case .playerUiStyle, .podcastVideoPreview, .podcastCardSubtitleOverlay, .coverStyle, .coverMotion, .lyricsStyle, .themeColor, .titleCollapse, .layoutAuto, .layoutSplit, .layoutTabletop: return .appearance
        default: return .tools
        }
    }

    var layoutPreference: MusicPlayerLayoutPreference? {
        switch self { case .layoutAuto: return .auto; case .layoutSplit: return .split; case .layoutTabletop: return .tabletop; default: return nil }
    }
}

func isMusicMoreMenuEntrySupportedForStyle(entry: MusicMoreMenuEntry, uiStyle: MusicPlayerUiStyle) -> Bool {
    switch entry {
    case .coverStyle, .titleCollapse: return uiStyle == .album
    case .podcastVideoPreview, .podcastCardSubtitleOverlay: return uiStyle == .podcast
    default: return true
    }
}

func resolveMusicMoreMenuSections(entries: [MusicMoreMenuEntry], hasCustomOrder: Bool) -> [MusicMoreMenuSection] {
    if entries.isEmpty { return [] }
    if hasCustomOrder { return [MusicMoreMenuSection(group: nil, entries: entries)] }
    return MusicMoreMenuGroup.allCases.compactMap { group in
        let groupEntries = entries.filter { $0.group == group }
        return groupEntries.isEmpty ? nil : MusicMoreMenuSection(group: group, entries: groupEntries)
    }
}