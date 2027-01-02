import Foundation

/// 上游 video/screen/TabletVideoLayout.kt 的 Swift 对照：平板/大屏视频详情布局（次级页签 TabletSecondaryTab 六项：COMMENTS 评论 w10v_comments、INTRO 简介 w10v_intro、RELATED 相关推荐 w10v_related_videos、COLLECTION 合集 w10v_collection、QUEUE 播放列表 w10v_playlist、OWNER_UPLOADS UP 投稿 w10v_up_uploads；次级弹幕动作区按屏宽解析动作布局策略，控制开关尾边距、开关按钮尺寸与图标尺寸，发送按钮宽 40dp 且最小触控高度达标；布局组件含 TabletVideoLayout、信息面板 TabletVideoInfoPane、次级内容 TabletSecondaryContent、合集面板 TabletCollectionPane、可滚动信息段 ScrollableVideoInfoSection、信息瀑布流项、相关推荐骨架、相关推荐可见性判定、相关推荐分区、合集条、热评预览、页签标签与次级页签记忆）。
struct TabletVideoLayoutSpecTab: Equatable {
    let id: String
    let label: String
    let labelKey: String
}

func resolveTabletVideoLayoutSpecSecondaryTabs() -> [TabletVideoLayoutSpecTab] {
    [
        TabletVideoLayoutSpecTab(id: "COMMENTS", label: "评论", labelKey: "w10v_comments"),
        TabletVideoLayoutSpecTab(id: "INTRO", label: "简介", labelKey: "w10v_intro"),
        TabletVideoLayoutSpecTab(id: "RELATED", label: "相关推荐", labelKey: "w10v_related_videos"),
        TabletVideoLayoutSpecTab(id: "COLLECTION", label: "合集", labelKey: "w10v_collection"),
        TabletVideoLayoutSpecTab(id: "QUEUE", label: "播放列表", labelKey: "w10v_playlist"),
        TabletVideoLayoutSpecTab(id: "OWNER_UPLOADS", label: "UP 投稿", labelKey: "w10v_up_uploads"),
    ]
}

func resolveTabletVideoLayoutSpecTabIndex(tabId: String) -> Int {
    resolveTabletVideoLayoutSpecSecondaryTabs().firstIndex { $0.id == tabId } ?? 0
}

func resolveTabletVideoLayoutSpecDefaultTab(hasCollection: Bool, hasQueue: Bool) -> String {
    if hasQueue { return "QUEUE" }
    if hasCollection { return "COLLECTION" }
    return "INTRO"
}

struct TabletVideoLayoutSpecDanmakuActionLayout: Equatable {
    let toggleTrailingPaddingDp: Float
    let toggleButtonSizeDp: Float
    let toggleIconSizeDp: Float
}

func resolveTabletVideoLayoutSpecDanmakuActionLayout(screenWidthDp: Float) -> TabletVideoLayoutSpecDanmakuActionLayout {
    let compact = screenWidthDp < 600
    return TabletVideoLayoutSpecDanmakuActionLayout(toggleTrailingPaddingDp: compact ? 4 : 8, toggleButtonSizeDp: compact ? 36 : 40, toggleIconSizeDp: compact ? 20 : 22)
}

func shouldShowTabletVideoLayoutSpecRelatedSection(relatedCount: Int, isIntroTab: Bool) -> Bool {
    isIntroTab && relatedCount > 0
}

func resolveTabletVideoLayoutSpecSendButtonWidthDp() -> Float { 40 }

func resolveTabletVideoLayoutSpecToggleActiveTintKey(liquidGlassEnabled: Bool) -> String {
    liquidGlassEnabled ? "selectionAccent.liquidGlass" : "selectionAccent.default"
}

func resolveTabletVideoLayoutSpecSkeletonItemCount(isWide: Bool) -> Int {
    isWide ? 6 : 4
}