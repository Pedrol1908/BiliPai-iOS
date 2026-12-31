import Foundation

/// 上游 HomeOverlayMotionPolicy.kt 的 Swift 对照：首页浮层/刷新提示/撤销按钮/侧边栏动效时长。
struct HomeOverlayMotionSpec: Equatable {
    let refreshTipEnterFadeDurationMillis: Int
    let refreshTipExitFadeDurationMillis: Int
    let refreshTipSlideDurationMillis: Int
    let undoFabFadeDurationMillis: Int
    let undoFabSlideDurationMillis: Int
    let previewOverlayFadeDurationMillis: Int
    let previewOverlayScaleDurationMillis: Int
    let sideNavEnterSlideDurationMillis: Int
    let sideNavExitSlideDurationMillis: Int
    let sideNavFadeDurationMillis: Int
}

enum HomeOverlayMotionPolicy {
    static func resolveSpec() -> HomeOverlayMotionSpec {
        HomeOverlayMotionSpec(
            refreshTipEnterFadeDurationMillis: 180,
            refreshTipExitFadeDurationMillis: 220,
            refreshTipSlideDurationMillis: 220,
            undoFabFadeDurationMillis: 200,
            undoFabSlideDurationMillis: 250,
            previewOverlayFadeDurationMillis: 200,
            previewOverlayScaleDurationMillis: 200,
            sideNavEnterSlideDurationMillis: 300,
            sideNavExitSlideDurationMillis: 250,
            sideNavFadeDurationMillis: 200
        )
    }
}
