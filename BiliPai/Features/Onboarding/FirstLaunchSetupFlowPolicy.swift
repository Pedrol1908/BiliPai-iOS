import Foundation

/// 上游 onboarding/FirstLaunchSetupPolicy.kt 的 Swift 对照：首次引导流程（4 步骤与 API33+ 液态玻璃步骤、前后步骤跳转、草稿默认与初始化归一（动态取色 API31+、玻璃 API33+）、开启玻璃强制底栏悬浮、暗色主题解析、Miuix 背景与 mockup 动效、自动演示门控、翻页缩放 1-0.05d/alpha 1-0.52d 与指示器 1-|exact-index|）。
enum FirstLaunchSetupStepSpec: String, Equatable {
    case themeStyle = "THEME_STYLE"
    case appearanceColor = "APPEARANCE_COLOR"
    case liquidGlass = "LIQUID_GLASS"
    case homeLayout = "HOME_LAYOUT"
}

struct FirstLaunchSetupDraftSpec: Equatable {
    var uiStyle: String = "MATERIAL3"
    var themeMode: String = "FOLLOW_SYSTEM"
    var dynamicColor: Bool = false
    var themeColorIndex: Int = 0
    var liquidGlassEnabled: Bool = true
    var displayMode: Int = 0
    var bottomBarFloating: Bool = true
    var bottomBarLabelMode: Int = 0
}

struct FirstLaunchPageVisualStateSpec: Equatable {
    let scale: Float
    let alpha: Float
}

let FIRST_LAUNCH_ACCENT_PRESET_INDICES: [Int] = [0, 1, 2, 3, 4, 5]
let FIRST_LAUNCH_DYNAMIC_COLOR_MIN_SDK = 31
let FIRST_LAUNCH_LIQUID_GLASS_MIN_SDK = 33

func allowsHomeChromeLiquidGlassSpec(sdkInt: Int) -> Bool {
    sdkInt >= FIRST_LAUNCH_LIQUID_GLASS_MIN_SDK
}

func shouldOfferDynamicColorOptionSpec(sdkInt: Int) -> Bool {
    sdkInt >= FIRST_LAUNCH_DYNAMIC_COLOR_MIN_SDK
}

func resolveFirstLaunchSetupStepsSpec(sdkInt: Int) -> [FirstLaunchSetupStepSpec] {
    var steps: [FirstLaunchSetupStepSpec] = [.themeStyle, .appearanceColor]
    if allowsHomeChromeLiquidGlassSpec(sdkInt: sdkInt) { steps.append(.liquidGlass) }
    steps.append(.homeLayout)
    return steps
}

func resolveNextFirstLaunchStepSpec(current: FirstLaunchSetupStepSpec, steps: [FirstLaunchSetupStepSpec]) -> FirstLaunchSetupStepSpec? {
    guard let index = steps.firstIndex(of: current), index >= 0, index < steps.count - 1 else { return nil }
    return steps[index + 1]
}

func resolvePreviousFirstLaunchStepSpec(current: FirstLaunchSetupStepSpec, steps: [FirstLaunchSetupStepSpec]) -> FirstLaunchSetupStepSpec? {
    guard let index = steps.firstIndex(of: current), index > 0 else { return nil }
    return steps[index - 1]
}

func resolveInitialFirstLaunchSetupDraftSpec(currentUiStyle: String, currentLiquidGlassEnabled: Bool, sdkInt: Int, currentThemeMode: String = "FOLLOW_SYSTEM", currentDynamicColor: Bool = false, currentThemeColorIndex: Int = 0, currentDisplayMode: Int = 0, currentBottomBarFloating: Bool = true, currentBottomBarLabelMode: Int = 0) -> FirstLaunchSetupDraftSpec {
    FirstLaunchSetupDraftSpec(uiStyle: currentUiStyle, themeMode: currentThemeMode, dynamicColor: shouldOfferDynamicColorOptionSpec(sdkInt: sdkInt) ? currentDynamicColor : false, themeColorIndex: max(currentThemeColorIndex, 0), liquidGlassEnabled: allowsHomeChromeLiquidGlassSpec(sdkInt: sdkInt) ? currentLiquidGlassEnabled : false, displayMode: currentDisplayMode == 1 ? 1 : 0, bottomBarFloating: currentBottomBarFloating, bottomBarLabelMode: min(max(currentBottomBarLabelMode, 0), 2))
}

func applyFirstLaunchLiquidGlassSelectionSpec(_ draft: FirstLaunchSetupDraftSpec, enabled: Bool) -> FirstLaunchSetupDraftSpec {
    var next = draft
    next.liquidGlassEnabled = enabled
    next.bottomBarFloating = enabled ? true : draft.bottomBarFloating
    return next
}

func shouldPersistLiquidGlassChoiceSpec(sdkInt: Int) -> Bool {
    allowsHomeChromeLiquidGlassSpec(sdkInt: sdkInt)
}

func resolveFirstLaunchSetupDarkThemeSpec(themeMode: String, systemInDarkTheme: Bool) -> Bool {
    if themeMode == "FOLLOW_SYSTEM" { return systemInDarkTheme }
    if themeMode == "DARK" { return true }
    return false
}

func resolveFirstLaunchBackgroundUsesMiuixAmbientSpec(uiStyle: String, currentStep: FirstLaunchSetupStepSpec, liquidGlassEnabled: Bool) -> Bool {
    uiStyle == "MIUIX" || (currentStep == .liquidGlass && liquidGlassEnabled)
}

func resolveFirstLaunchMockupAmbientMotionSpec(style: String, selected: Bool, reduceMotion: Bool) -> Bool {
    style == "MIUIX" && selected && !reduceMotion
}

func shouldRunLiquidGlassPreviewAutoDemoSpec(liquidGlassEnabled: Bool, reduceMotion: Bool, userInteracted: Bool, gateActive: Bool) -> Bool {
    liquidGlassEnabled && !reduceMotion && !userInteracted && gateActive
}

func resolveFirstLaunchPageVisualStateSpec(pageOffset: Float, reduceMotion: Bool) -> FirstLaunchPageVisualStateSpec {
    if reduceMotion { return FirstLaunchPageVisualStateSpec(scale: 1, alpha: 1) }
    let distance = min(max(abs(pageOffset), 0), 1)
    return FirstLaunchPageVisualStateSpec(scale: 1 - 0.05 * distance, alpha: 1 - 0.52 * distance)
}

func resolveFirstLaunchStepIndicatorFractionSpec(pageIndex: Int, currentPage: Int, currentPageOffsetFraction: Float, reduceMotion: Bool) -> Float {
    if reduceMotion { return pageIndex == currentPage ? 1 : 0 }
    let exactPage = Float(currentPage) + currentPageOffsetFraction
    return min(max(1 - abs(exactPage - Float(pageIndex)), 0), 1)
}