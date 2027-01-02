import Foundation

/// 上游 plugin/bpx/BpxWorkshopComponents.kt 的 Swift 对照：BPX 扩展工坊（14 个挂载槽位筛选与中文标签、多槽位去重以 · 连接与安全模式横幅门控）。
let BPX_SLOT_FILTER_LABELS: [String: String] = [
    "": "全部",
    "detail.companion": "详情伴侣",
    "action.menu": "快捷菜单",
    "player.track": "播放器轨道",
    "player.control": "播放控制",
    "home.lens": "推荐重排",
    "channel.feed": "独立频道",
    "search.source": "聚合搜索",
    "media.detail": "媒体详情",
    "media.resolve": "播放解析",
    "community.craft": "评论增强",
    "comment.composer": "评论扩展键盘",
    "feed.pipe": "内容过滤",
    "theme.skin": "界面主题",
]

func formatBpxSlotLabelsSpec(_ slots: [String]) -> String {
    var seen = Set<String>()
    var labels: [String] = []
    for slot in slots where seen.insert(slot).inserted {
        labels.append(BPX_SLOT_FILTER_LABELS[slot] ?? slot)
    }
    return labels.joined(separator: " · ")
}

func shouldShowBpxSafeModeBanner(trippedExtensionCount: Int) -> Bool { trippedExtensionCount > 0 }

func bpxSlotFilterMatches(slot: String, selectedFilter: String) -> Bool {
    selectedFilter.isEmpty || slot == selectedFilter
}