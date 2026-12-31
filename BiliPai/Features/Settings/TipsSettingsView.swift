import SwiftUI

/// 使用技巧（适配上游 TipsSettingsScreen，按 iOS 交互整理）
struct TipsSettingsView: View {
    private struct Tip: Identifiable {
        let id = UUID()
        let icon: String
        let title: String
        let content: String
    }

    private let basicTips: [Tip] = [
        Tip(icon: "play.rectangle", title: "全屏播放手势", content: "播放器双击画面左半区快退 10 秒、右半区快进 10 秒；上下滑动左半区调亮度、右半区调音量；长按画面可临时 2 倍速播放。"),
        Tip(icon: "arrow.triangle.2.circlepath", title: "首页换一换与不感兴趣", content: "推荐页顶部「换一换」可获取新一批内容；长按视频卡片可选择「不感兴趣」，本地隐藏后可在设置的内容显示中恢复。"),
        Tip(icon: "magnifyingglass", title: "搜索筛选", content: "顶部搜索支持视频、用户、番剧、专栏与直播分类切换，视频支持排序、时长、发布时间等筛选，搜索历史会保留最近记录。"),
        Tip(icon: "clock.arrow.circlepath", title: "历史与稍后再看", content: "「我的」页观看历史支持关键词搜索与单条/清空删除；视频详情页操作栏可加入稍后再看，列表内支持搜索与批量缓存。")
    ]

    private let playerTips: [Tip] = [
        Tip(icon: "captions.bubble", title: "字幕与画面", content: "设置页可调整字幕字号、背景不透明度与字幕延迟；播放器工具菜单可导入本地字幕、切换清晰度、使用画中画与 AirPlay 投屏。"),
        Tip(icon: "list.bullet", title: "弹幕管理", content: "播放器工具菜单可打开弹幕列表并跳转时间点、导出 XML/ASS、进入关键词屏蔽；发送弹幕可调整颜色与位置，直播弹幕设置可调字号/透明度/显示行数及清空弹幕。"),
        Tip(icon: "scissors", title: "视频截取与明信片", content: "播放器工具菜单可截取视频片段或生成台词明信片，完成后支持系统分享与保存到相册；截图也可识别画面文字。"),
        Tip(icon: "arrow.down.circle", title: "离线缓存", content: "详情页离线缓存支持选择 480P/720P/1080P/1080P+/4K 清晰度与断点续传；离线缓存页可全部暂停/继续、清除已完成、限制仅 Wi-Fi 下载，并支持离线双流播放。")
    ]

    private let advancedTips: [Tip] = [
        Tip(icon: "sparkles", title: "AI 助手与总结", content: "在设置中配置兼容 OpenAI 的接口地址、API Key 与模型后可进行 AI 对话并测试连接；视频详情页可生成 AI 总结、复制总结或保存为私有视频笔记。"),
        Tip(icon: "line.3.horizontal.decrease.circle", title: "内容过滤", content: "设置页支持信息流关键词/UP 主/时长规则与 JavaScriptCore 插件过滤；评论本地屏蔽支持作者、昵称、关键词、等级、带货、重复刷屏与 AI 回复过滤。"),
        Tip(icon: "eye.slash", title: "过滤记录与黑名单", content: "过滤记录保留最近被隐藏的视频/评论/弹幕/动态及原因，支持放行关键词、解除拉黑和清理；UP 主黑名单支持 JSON 分享/导入，视频详情页 UP 主行可一键拉黑。"),
        Tip(icon: "lock.shield", title: "隐私与个性化", content: "支持无痕模式、隐私内容锁定（面容 ID/触控 ID/锁屏密码）、深夜睡眠提醒、首页壁纸、外观配方、多套设置备份（JSON 文件）与 WebDAV 自动备份。")
    ]

    var body: some View {
        List {
            Section("基础使用") { ForEach(basicTips) { tipRow($0) } }
            Section("播放器与离线") { ForEach(playerTips) { tipRow($0) } }
            Section("进阶功能") { ForEach(advancedTips) { tipRow($0) } }
        }
        .listStyle(.insetGrouped)
        .navigationTitle("使用技巧")
        .navigationBarTitleDisplayMode(.inline)
    }

    private func tipRow(_ tip: Tip) -> some View {
        HStack(alignment: .top, spacing: 10) {
            Image(systemName: tip.icon)
                .font(.subheadline.weight(.semibold))
                .foregroundStyle(BiliPalette.rose)
                .frame(width: 24)
            VStack(alignment: .leading, spacing: 3) {
                Text(tip.title).font(.subheadline.weight(.semibold))
                Text(tip.content).font(.caption).foregroundStyle(.secondary)
            }
        }
        .padding(.vertical, 2)
    }
}
