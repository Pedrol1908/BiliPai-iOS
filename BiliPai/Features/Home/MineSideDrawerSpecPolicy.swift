import Foundation

/// 上游 home/components/MineSideDrawer.kt 的 Swift 对照：首页侧边抽屉（抽屉宽度与布局策略按窗口宽解析（中/大屏不再沿用 360dp 上限），底部占位高度由布局策略与底部遮挡高度推导；条目顺序与隐藏集合来自设置，默认 DEFAULT_HOME_DRAWER_ITEM_ORDER_IDS；支持条目排序弹窗（showOrderDialog）与保存回调 onSaveDrawerMenuConfig(order, hidden)；条目涵盖 历史/收藏/点赞/番剧/下载/稍后再看/收件箱/听视频/设置/个人页（带 Dp 宽度参数）/切换账号（可空）；视觉支持 haze 模糊、miuixBackdrop、液态玻璃与皮肤背景图/底部裁切/着色；用户信息展示等级与 VIP 徽章）。
let MINE_DRAWER_DEFAULT_ORDER = "DEFAULT_HOME_DRAWER_ITEM_ORDER_IDS"

struct MineSideDrawerLayoutPolicySpec: Equatable {
    let maxWidthDp: Float
    let horizontalPaddingDp: Float
    let itemHeightDp: Float
    let headerHeightDp: Float
}

struct MineSideDrawerInputsSpec: Equatable {
    var windowWidthDp: Int
    var drawerItemOrder: [String]
    var drawerHiddenItems: Set<String>
    var bottomOverlayHeightDp: Float
    var isBlurEnabled: Bool
    var liquidGlassEnabled: Bool
    var hasSkinBackground: Bool
    var hasSkinBottomTrim: Bool
    var hasHazeState: Bool
    var hasMiuixBackdrop: Bool
}

func resolveMineDrawerWidthDpSpec(screenWidthDp: Int, policyMaxWidthDp: Float) -> Float {
    min(Float(max(screenWidthDp, 0)), policyMaxWidthDp)
}

func resolveMineDrawerFooterSpacerHeightDpSpec(policyFooterSpacerDp: Float, bottomOverlayHeightDp: Float) -> Float {
    policyFooterSpacerDp + bottomOverlayHeightDp
}

func resolveMineDrawerVisibleItemIdsSpec(order: [String], hidden: Set<String>) -> [String] {
    order.filter { !hidden.contains($0) }
}

func shouldShowMineDrawerOrderDialogSpec(showOrderDialog: Bool) -> Bool {
    showOrderDialog
}

func shouldSaveMineDrawerMenuConfigSpec(hasCallback: Bool) -> Bool {
    hasCallback
}

func resolveMineDrawerDefaultOrderWhenEmptySpec(configured: [String]) -> [String] {
    configured.isEmpty ? [MINE_DRAWER_DEFAULT_ORDER] : configured
}

func shouldShowMineDrawerAccountSwitchSpec(hasHandler: Bool) -> Bool {
    hasHandler
}

func shouldUseMineDrawerHazeSpec(isBlurEnabled: Bool, hasHazeState: Bool) -> Bool {
    isBlurEnabled && hasHazeState
}

func shouldUseMineDrawerMiuixBackdropSpec(hasBackdrop: Bool) -> Bool {
    hasBackdrop
}

func shouldUseMineDrawerLiquidGlassSpec(liquidGlassEnabled: Bool) -> Bool {
    liquidGlassEnabled
}

func shouldApplyMineDrawerSkinBackgroundSpec(hasSkinBackground: Bool) -> Bool {
    hasSkinBackground
}

func shouldApplyMineDrawerSkinBottomTrimSpec(hasSkinBottomTrim: Bool) -> Bool {
    hasSkinBottomTrim
}

func resolveMineDrawerProfileClickWidthSpec(drawerWidthDp: Float) -> Float {
    drawerWidthDp
}

func resolveMineDrawerHiddenItemIdsSpec(hidden: Set<String>) -> [String] {
    hidden.sorted()
}

func shouldCloseMineDrawerAfterItemClickSpec() -> Bool {
    true
}

func resolveMineDrawerScrollContentEnabledSpec() -> Bool {
    true
}

func resolveMineDrawerLayoutWindowKeySpec(windowWidthDp: Int) -> Int {
    windowWidthDp
}

func resolveMineDrawerLiquidGlassTuningDefaultSpec() -> Float {
    0.5
}

func shouldShowMineDrawerUserVipBadgeSpec(vipLabel: String) -> Bool {
    !vipLabel.trimmingCharacters(in: .whitespaces).isEmpty
}

func resolveMineDrawerLogoutActionSpec() -> String {
    "logout"
}