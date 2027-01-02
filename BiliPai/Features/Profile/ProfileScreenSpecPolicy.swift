import Foundation

/// 上游 profile/ProfileScreen.kt 的 Swift 对照：个人页（顶栏登录点击仅在未登录时启用；壁纸条行动作列数屏宽<360 为 2 否则 3；标题行数模式：列数为 3 且屏宽在 360 至 430 之间时两行，否则单行；两行拆分取前 2 字与其余；混合带高 196dp；壁纸解码尺寸宽 = (max(320, 屏宽)*密度) 取整并钳制 720..1440，高 = 宽*16/9 且不小于 1280；动作模糊需头部或底栏模糊任一开启；沉浸背景渲染只取决于是否有顶图（不因过渡预算丢弃静态壁纸）；顶栏遮罩 alpha 恒 0；固定顶栏渐隐范围 120px，列表首项索引>0 时遮罩 1，否则偏移/范围钳制 0..1；状态栏浅色判定：非分栏且沉浸返回 false，否则取反暗色主题；滚动固定顶栏恒真；历史服务入口仅在底栏可见页签不含 HISTORY（忽略大小写）时显示；皮肤背景图路径分栏优先方形图否则宽图，空白回退另一张；皮肤视频循环模式按播放模式解析；页面组件含内容、背景、皮肤视频背景、空间内容、固定顶栏与背景、信息流列、顶部操作、导航图标按钮、快捷入口面板、年度报告卡、报告卡、头部 hero、内容弹层、头部、身份抽屉、元信息芯片、统计、页签、页签主体、主页、服务、收藏夹条与追番条）。
let PROFILE_SCREEN_SPEC_PINNED_TOP_CHROME_FADE_RANGE_PX: Int = 120

enum ProfileScreenSpecWallpaperActionLabelMode: String, CaseIterable {
    case singleLine = "SINGLE_LINE"
    case twoLine = "TWO_LINE"
}

func shouldEnableProfileScreenSpecHeaderLoginClick(isLogin: Bool) -> Bool {
    !isLogin
}

func resolveProfileScreenSpecWallpaperActionColumnCount(screenWidthDp: Int) -> Int {
    screenWidthDp < 360 ? 2 : 3
}

func resolveProfileScreenSpecWallpaperActionLabelMode(screenWidthDp: Int, columnCount: Int) -> ProfileScreenSpecWallpaperActionLabelMode {
    (columnCount == 3 && screenWidthDp >= 360 && screenWidthDp < 430) ? .twoLine : .singleLine
}

func resolveProfileScreenSpecWallpaperActionTitleLines(title: String, labelMode: ProfileScreenSpecWallpaperActionLabelMode) -> [String] {
    if labelMode == .singleLine || title.count <= 2 { return [title] }
    return [String(title.prefix(2)), String(title.dropFirst(2))]
}

func resolveProfileScreenSpecWallpaperBlendBandDp(topBannerHeightDp: Float) -> Float {
    196
}

func resolveProfileScreenSpecWallpaperDecodeSizePx(screenWidthDp: Int, density: Float) -> (width: Int, height: Int) {
    let raw = Double(max(320, screenWidthDp)) * Double(max(0, density))
    let width = min(max(Int(raw), 720), 1440)
    let height = max(width * 16 / 9, 1280)
    return (width, height)
}

func resolveProfileScreenSpecWallpaperActionBlurEnabled(headerBlurEnabled: Bool, bottomBarBlurEnabled: Bool) -> Bool {
    headerBlurEnabled || bottomBarBlurEnabled
}

func shouldRenderProfileScreenSpecImmersiveBackground(hasTopPhoto: Bool, deferImmersiveRenderBudget: Bool) -> Bool {
    hasTopPhoto
}

func resolveProfileScreenSpecTopBarScrimAlpha(isImmersive: Bool, collapsedFraction: Float) -> Float {
    0
}

func resolveProfileScreenSpecPinnedTopChromeScrim(firstVisibleItemIndex: Int, firstVisibleItemScrollOffset: Int, fadeRangePx: Int = PROFILE_SCREEN_SPEC_PINNED_TOP_CHROME_FADE_RANGE_PX) -> Float {
    if firstVisibleItemIndex > 0 { return 1 }
    if fadeRangePx <= 0 { return 0 }
    return min(max(Float(firstVisibleItemScrollOffset) / Float(fadeRangePx), 0), 1)
}

func resolveProfileScreenSpecLightStatusBars(isImmersive: Bool, useSplitLayout: Bool, isDarkTheme: Bool) -> Bool {
    if !useSplitLayout && isImmersive { return false }
    return !isDarkTheme
}

func shouldPinProfileScreenSpecTopBarOnScroll(useSplitLayout: Bool) -> Bool {
    true
}

func shouldShowProfileScreenSpecHistoryService(bottomBarVisibleTabIds: [String]) -> Bool {
    !bottomBarVisibleTabIds.contains { $0.uppercased() == "HISTORY" }
}

func resolveProfileScreenSpecSkinBackgroundImagePath(useSplitLayout: Bool, wideImagePath: String?, squaredImagePath: String?) -> String? {
    let preferred = useSplitLayout ? squaredImagePath : wideImagePath
    let fallback = useSplitLayout ? wideImagePath : squaredImagePath
    if let preferred = preferred, !preferred.trimmingCharacters(in: .whitespaces).isEmpty { return preferred }
    if let fallback = fallback, !fallback.trimmingCharacters(in: .whitespaces).isEmpty { return fallback }
    return nil
}

func resolveProfileScreenSpecSkinVideoRepeatMode(playMode: String?) -> Int {
    guard let playMode = playMode?.uppercased() else { return 0 }
    return (playMode == "LOOP" || playMode == "SINGLE") ? 1 : 0
}

func resolveProfileScreenSpecAvatarEntranceAvailable(hasAvatarEntrance: Bool) -> Bool {
    hasAvatarEntrance
}