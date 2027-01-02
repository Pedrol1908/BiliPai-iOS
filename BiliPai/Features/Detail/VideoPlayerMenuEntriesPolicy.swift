import Foundation

/// 上游 video/ui/components/VideoPlayerMenuEntries.kt 的 Swift 对照：全屏更多菜单条目（附近接力/稍后再看/笔记/缓存/保存封面/定时/A-B 循环/播放地址/章节等按设置与状态显隐排序）。
struct VideoPlayerMenuEntrySpec: Equatable {
    var id: String
    var title: String
    var enabled: Bool
}

let VIDEO_PLAYER_MORE_MENU_ENTRIES: [(id: String, title: String)] = [
    ("nearby_handoff", "设备接力"), ("watch_later", "稍后再看（添加 / 移出）"), ("notes", "查看笔记"),
    ("download", "离线缓存"), ("save_cover", "保存封面"), ("sleep_timer", "定时关闭"),
    ("ab_loop", "A-B 区间循环"), ("play_url", "播放地址"), ("chapters", "章节")
]

func resolveVideoPlayerMenuEntriesSpec(nearbyEnabled: Bool, hasNotes: Bool, canDownload: Bool, hasCover: Bool, hasChapters: Bool, isPlaying: Bool) -> [VideoPlayerMenuEntrySpec] {
    VIDEO_PLAYER_MORE_MENU_ENTRIES.compactMap { entry in
        switch entry.id {
        case "nearby_handoff": return nearbyEnabled ? VideoPlayerMenuEntrySpec(id: entry.id, title: entry.title, enabled: true) : nil
        case "notes": return hasNotes ? VideoPlayerMenuEntrySpec(id: entry.id, title: entry.title, enabled: true) : nil
        case "download": return canDownload ? VideoPlayerMenuEntrySpec(id: entry.id, title: entry.title, enabled: true) : nil
        case "save_cover": return hasCover ? VideoPlayerMenuEntrySpec(id: entry.id, title: entry.title, enabled: true) : nil
        case "chapters": return hasChapters ? VideoPlayerMenuEntrySpec(id: entry.id, title: entry.title, enabled: true) : nil
        default: return VideoPlayerMenuEntrySpec(id: entry.id, title: entry.title, enabled: isPlaying)
        }
    }
}