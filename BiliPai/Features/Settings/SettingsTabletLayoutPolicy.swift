import Foundation

/// 上游 SettingsTabletLayoutPolicy.kt 的 Swift 对照：设置页平板分栏布局策略。
struct SettingsTabletLayoutPolicy: Equatable {
    let primaryRatio: Float
    let masterPanePaddingDp: Int
    let detailPanePaddingDp: Int
    let detailMaxWidthDp: Int
    let rootPanelMaxWidthDp: Int
}

enum SettingsTabletLayoutPolicyResolver {
    static func shouldUseSplitLayout(widthDp: Int, hasVerticalSeparatingHinge: Bool = false) -> Bool {
        widthDp >= 840 || (hasVerticalSeparatingHinge && widthDp >= 600)
    }

    static func shouldRenderSinglePaneContent(widthDp: Int, forceSinglePaneContent: Bool, hasVerticalSeparatingHinge: Bool = false) -> Bool {
        forceSinglePaneContent || !shouldUseSplitLayout(widthDp: widthDp, hasVerticalSeparatingHinge: hasVerticalSeparatingHinge)
    }

    static func resolvePolicy(widthDp: Int) -> SettingsTabletLayoutPolicy {
        if widthDp >= 1600 { return SettingsTabletLayoutPolicy(primaryRatio: 0.30, masterPanePaddingDp: 20, detailPanePaddingDp: 28, detailMaxWidthDp: 920, rootPanelMaxWidthDp: 700) }
        if widthDp >= 840 { return SettingsTabletLayoutPolicy(primaryRatio: 0.35, masterPanePaddingDp: 16, detailPanePaddingDp: 24, detailMaxWidthDp: 800, rootPanelMaxWidthDp: 600) }
        return SettingsTabletLayoutPolicy(primaryRatio: 0.44, masterPanePaddingDp: 12, detailPanePaddingDp: 16, detailMaxWidthDp: 640, rootPanelMaxWidthDp: 540)
    }
}