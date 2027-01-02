import Foundation

/// 上游 MineSideDrawerVisualPolicy.kt 的 Swift 对照：侧边抽屉玻璃调色板与遮罩透明度。
enum MineSideDrawerMotionBudget: Equatable {
    case full, reduced
}

struct DrawerGlassPalette: Equatable {
    let drawerBaseAlpha: Float
    let itemSurfaceAlpha: Float
    let itemBorderAlpha: Float
    let dividerAlpha: Float
    let hazeBackgroundAlpha: Float
    let hazeTintAlpha: Float
}

enum MineSideDrawerVisualPolicy {
    static func resolveDrawerGlassPalette(isDark: Bool, blurEnabled: Bool, budget: MineSideDrawerMotionBudget = .full) -> DrawerGlassPalette {
        if !blurEnabled {
            if isDark {
                return DrawerGlassPalette(drawerBaseAlpha: 0.94, itemSurfaceAlpha: 0.22, itemBorderAlpha: 0.28, dividerAlpha: 0.30, hazeBackgroundAlpha: 0.60, hazeTintAlpha: 0.40)
            }
            return DrawerGlassPalette(drawerBaseAlpha: 0.95, itemSurfaceAlpha: 0.84, itemBorderAlpha: 0.12, dividerAlpha: 0.18, hazeBackgroundAlpha: 0.64, hazeTintAlpha: 0.34)
        }
        if budget == .reduced {
            if isDark {
                return DrawerGlassPalette(drawerBaseAlpha: 0.48, itemSurfaceAlpha: 0.24, itemBorderAlpha: 0.24, dividerAlpha: 0.24, hazeBackgroundAlpha: 0.36, hazeTintAlpha: 0.18)
            }
            return DrawerGlassPalette(drawerBaseAlpha: 0.44, itemSurfaceAlpha: 0.24, itemBorderAlpha: 0.14, dividerAlpha: 0.16, hazeBackgroundAlpha: 0.30, hazeTintAlpha: 0.10)
        }
        if isDark {
            return DrawerGlassPalette(drawerBaseAlpha: 0.34, itemSurfaceAlpha: 0.20, itemBorderAlpha: 0.24, dividerAlpha: 0.24, hazeBackgroundAlpha: 0.24, hazeTintAlpha: 0.14)
        }
        return DrawerGlassPalette(drawerBaseAlpha: 0.30, itemSurfaceAlpha: 0.20, itemBorderAlpha: 0.14, dividerAlpha: 0.16, hazeBackgroundAlpha: 0.18, hazeTintAlpha: 0.06)
    }

    static func resolveHomeDrawerScrimAlpha(blurEnabled: Bool) -> Float {
        blurEnabled ? 0.14 : 0.28
    }
}