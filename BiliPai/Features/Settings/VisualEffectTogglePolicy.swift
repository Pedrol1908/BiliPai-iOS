import Foundation

/// 上游 VisualEffectTogglePolicy.kt 的 Swift 对照：顶栏模糊/渐进模糊与底栏模糊/液态玻璃互斥切换状态。
struct TopBarVisualEffectState: Equatable { let headerBlurEnabled: Bool; let progressiveTopBlurEnabled: Bool }
struct BottomBarVisualEffectState: Equatable { let bottomBarBlurEnabled: Bool; let liquidGlassEnabled: Bool }

enum VisualEffectTogglePolicy {
    static func resolveTopBarBlurToggleState(enableHeaderBlur: Bool, currentProgressiveTopBlurEnabled: Bool = false) -> TopBarVisualEffectState {
        TopBarVisualEffectState(headerBlurEnabled: enableHeaderBlur, progressiveTopBlurEnabled: enableHeaderBlur ? false : currentProgressiveTopBlurEnabled)
    }

    static func resolveProgressiveTopBlurToggleState(enableProgressiveTopBlur: Bool, currentHeaderBlurEnabled: Bool = false) -> TopBarVisualEffectState {
        TopBarVisualEffectState(headerBlurEnabled: enableProgressiveTopBlur ? false : currentHeaderBlurEnabled, progressiveTopBlurEnabled: enableProgressiveTopBlur)
    }

    static func resolveBottomBarBlurToggleState(enableBottomBarBlur: Bool, currentLiquidGlassEnabled: Bool) -> BottomBarVisualEffectState {
        BottomBarVisualEffectState(bottomBarBlurEnabled: enableBottomBarBlur, liquidGlassEnabled: enableBottomBarBlur ? false : currentLiquidGlassEnabled)
    }

    static func resolveLiquidGlassToggleState(enableLiquidGlass: Bool, currentBottomBarBlurEnabled: Bool) -> BottomBarVisualEffectState {
        BottomBarVisualEffectState(bottomBarBlurEnabled: enableLiquidGlass ? false : currentBottomBarBlurEnabled, liquidGlassEnabled: enableLiquidGlass)
    }
}