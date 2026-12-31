import Foundation

/// 上游 MineSideDrawerLayoutPolicy.kt 的 Swift 对照：侧边抽屉按屏幕宽度的布局参数与宽度/底部占位计算。
struct MineSideDrawerLayoutPolicy: Equatable {
    let drawerWidthFraction: Float
    let drawerMinWidthDp: Int
    let drawerMaxWidthDp: Int
    let drawerEdgeRadiusDp: Int
    let contentVerticalPaddingDp: Int
    let sectionHorizontalPaddingDp: Int
    let profileRowPaddingDp: Int
    let profileAvatarSizeDp: Int
    let profileChevronSizeDp: Int
    let dividerHorizontalPaddingDp: Int
    let dividerVerticalPaddingDp: Int
    let footerSpacerHeightDp: Int
    let badgeFontSp: Int
}

func resolveMineSideDrawerLayoutPolicy(widthDp: Int) -> MineSideDrawerLayoutPolicy {
    if widthDp >= 1600 {
        return MineSideDrawerLayoutPolicy(drawerWidthFraction: 0.42, drawerMinWidthDp: 320, drawerMaxWidthDp: 520, drawerEdgeRadiusDp: 18, contentVerticalPaddingDp: 14, sectionHorizontalPaddingDp: 16, profileRowPaddingDp: 14, profileAvatarSizeDp: 52, profileChevronSizeDp: 20, dividerHorizontalPaddingDp: 20, dividerVerticalPaddingDp: 10, footerSpacerHeightDp: 24, badgeFontSp: 10)
    }
    if widthDp >= 1200 {
        return MineSideDrawerLayoutPolicy(drawerWidthFraction: 0.48, drawerMinWidthDp: 300, drawerMaxWidthDp: 460, drawerEdgeRadiusDp: 16, contentVerticalPaddingDp: 14, sectionHorizontalPaddingDp: 14, profileRowPaddingDp: 13, profileAvatarSizeDp: 48, profileChevronSizeDp: 18, dividerHorizontalPaddingDp: 18, dividerVerticalPaddingDp: 9, footerSpacerHeightDp: 20, badgeFontSp: 10)
    }
    if widthDp >= 600 {
        return MineSideDrawerLayoutPolicy(drawerWidthFraction: 0.56, drawerMinWidthDp: 300, drawerMaxWidthDp: 420, drawerEdgeRadiusDp: 16, contentVerticalPaddingDp: 13, sectionHorizontalPaddingDp: 13, profileRowPaddingDp: 12, profileAvatarSizeDp: 46, profileChevronSizeDp: 17, dividerHorizontalPaddingDp: 17, dividerVerticalPaddingDp: 8, footerSpacerHeightDp: 18, badgeFontSp: 9)
    }
    return MineSideDrawerLayoutPolicy(drawerWidthFraction: 0.72, drawerMinWidthDp: 280, drawerMaxWidthDp: 360, drawerEdgeRadiusDp: 16, contentVerticalPaddingDp: 12, sectionHorizontalPaddingDp: 12, profileRowPaddingDp: 12, profileAvatarSizeDp: 44, profileChevronSizeDp: 16, dividerHorizontalPaddingDp: 16, dividerVerticalPaddingDp: 8, footerSpacerHeightDp: 16, badgeFontSp: 9)
}

func resolveMineSideDrawerWidthDp(screenWidthDp: Int, policy: MineSideDrawerLayoutPolicy) -> Int {
    let target = Int((Float(screenWidthDp) * policy.drawerWidthFraction).rounded())
    return min(max(target, policy.drawerMinWidthDp), policy.drawerMaxWidthDp)
}

func resolveMineSideDrawerFooterSpacerHeightDp(policy: MineSideDrawerLayoutPolicy, bottomOverlayHeightDp: Int) -> Int {
    policy.footerSpacerHeightDp + max(0, bottomOverlayHeightDp)
}