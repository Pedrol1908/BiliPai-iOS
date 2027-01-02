import Foundation

/// 上游 plugin/bpx/BpxInstallAuditSheet.kt 的 Swift 对照：BPX 安装审计面板（安装来源中文标签与 13 类挂载槽位 + action.menu 目标的中文名称/说明对）。
func formatBpxOriginLabel(_ origin: String) -> String {
    if origin.hasPrefix("registry:") {
        let rest = String(origin.dropFirst("registry:".count))
        return URL(string: rest)?.host ?? "订阅源"
    }
    if origin.hasPrefix("url:") {
        let rest = String(origin.dropFirst("url:".count))
        return URL(string: rest)?.host ?? rest
    }
    switch origin {
    case "rollback": return "本机上一版"
    case "dev_server": return "本地开发推送"
    case "offline_code": return "离线分享码"
    case "clipboard_paste": return "剪贴板粘贴"
    default: return "本地文件"
    }
}

func formatBpxMountDisplayPair(slot: String, actionTarget: String? = nil) -> (title: String, description: String) {
    switch slot {
    case "feed.pipe": return ("信息流规则", "过滤与角标改写")
    case "detail.companion": return ("详情伴侣", "视频详情扩展面板")
    case "player.track": return ("播放器轨道", "章节、字幕与外挂弹幕")
    case "player.control": return ("播放控制", "监听事件与受控操作")
    case "home.lens": return ("推荐重排", "首页推荐候选重排")
    case "channel.feed": return ("独立频道", "全屏频道内容源")
    case "search.source": return ("聚合搜索", "关键词扩展检索")
    case "media.detail": return ("媒体详情", "剧集选集与节目单")
    case "media.resolve": return ("播放解析", "按需解析音视频流")
    case "community.craft": return ("评论增强", "评论摘要与刷屏折叠")
    case "comment.composer": return ("评论键盘", "扩展键盘与表情包")
    case "theme.skin": return ("界面主题", "三材质配色方案")
    case "action.menu":
        switch actionTarget {
        case "CARD": return ("卡片菜单", "视频卡片快捷动作")
        case "RELATED": return ("相关推荐菜单", "相关视频快捷动作")
        case "PLAYER": return ("播放器菜单", "播放器更多快捷动作")
        case "COMMENT": return ("评论菜单", "单条评论快捷动作")
        default: return ("详情菜单", "视频详情快捷动作")
        }
    default: return (slot, slot)
    }
}