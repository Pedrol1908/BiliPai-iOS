import Foundation

/// 上游 onboarding/FirstLaunchSetupScreen.kt 的 Swift 对照：首次启动配置页（步骤分页用 PagerState 与 AnimatedContent，步进切换用 slideInHorizontally/slideOutHorizontally 叠加淡入淡出，控件选择用 scaleIn/scaleOut；主题预览包裹 PureBiliBiliTheme 与 ThemeColors 并支持 formatMd3CustomColorHex 自定义色；玻璃与动态取色按 AppUiStyle 与 LocalAppThemeConfig；步骤草稿沿用 FirstLaunchSetupDraft（uiStyle/themeMode/dynamicColor/themeColorIndex/liquidGlassEnabled/displayMode/bottomBarFloating/bottomBarLabelMode）与 resolveFirstLaunchSetupSteps(sdkInt)；顶部返回与关闭按钮（ArrowBack/Close）、safeDrawing 内边距；减少动效时改用 Crossfade 或 snap 过渡；触感反馈与 selected 语义；结束进入主界面）。
let FIRST_LAUNCH_SCREEN_CLOSE_BUTTON_SIZE_DP: Float = 40
let FIRST_LAUNCH_SCREEN_NEXT_BUTTON_MIN_HEIGHT_DP: Float = 48

struct FirstLaunchScreenStateSpec: Equatable {
    var stepIndex: Int = 0
    var stepCount: Int = 4
    var canGoBack: Bool = false
    var canFinish: Bool = false
    var finishing: Bool = false
}

func resolveFirstLaunchStepCountSpec(stepKeys: [String]) -> Int {
    max(stepKeys.count, 1)
}

func resolveFirstLaunchPageForIndexSpec(index: Int, stepCount: Int) -> Int {
    guard stepCount > 0 else { return 0 }
    return min(max(index, 0), stepCount - 1)
}

func shouldAllowFirstLaunchBackSpec(stepIndex: Int) -> Bool {
    stepIndex > 0
}

func shouldAllowFirstLaunchNextSpec(finishing: Bool) -> Bool {
    !finishing
}

func resolveFirstLaunchNextStepIndexSpec(current: Int, stepCount: Int) -> Int {
    min(current + 1, max(stepCount - 1, 0))
}

func resolveFirstLaunchPrevStepIndexSpec(current: Int) -> Int {
    max(current - 1, 0)
}

func shouldFinishFirstLaunchSpec(stepIndex: Int, stepCount: Int) -> Bool {
    stepCount > 0 && stepIndex >= stepCount - 1
}

func resolveFirstLaunchTransitionKindSpec(reduceMotion: Bool) -> String {
    reduceMotion ? "crossfade" : "slideHorizontal"
}

func shouldUseFirstLaunchSnapSpec(reduceMotion: Bool) -> Bool {
    reduceMotion
}

func resolveFirstLaunchAccentPresetIndicesSpec() -> [Int] {
    [0, 1, 2, 3, 4, 5]
}

func resolveFirstLaunchStepKeysSpec(sdkInt: Int, glassAllowed: Bool) -> [String] {
    var steps = ["THEME_STYLE", "APPEARANCE_COLOR"]
    if glassAllowed { steps.append("LIQUID_GLASS") }
    steps.append("HOME_LAYOUT")
    return steps
}

func shouldAllowFirstLaunchDynamicColorSpec(sdkInt: Int) -> Bool {
    sdkInt >= 31
}

func shouldUseFirstLaunchGlassPreviewSpec(liquidGlassEnabled: Bool) -> Bool {
    liquidGlassEnabled
}

func resolveFirstLaunchCloseButtonSizeDpSpec() -> Float {
    FIRST_LAUNCH_SCREEN_CLOSE_BUTTON_SIZE_DP
}

func resolveFirstLaunchNextButtonMinHeightDpSpec() -> Float {
    FIRST_LAUNCH_SCREEN_NEXT_BUTTON_MIN_HEIGHT_DP
}

func shouldShowFirstLaunchBackButtonSpec(stepIndex: Int) -> Bool {
    stepIndex > 0
}

func shouldShowFirstLaunchCloseButtonSpec() -> Bool {
    true
}

func resolveFirstLaunchBottomActionLabelResourceSpec(isLastStep: Bool) -> String {
    isLastStep ? "w15_onboarding_finish" : "w15_onboarding_next"
}

func shouldDisableFirstLaunchActionsWhileFinishingSpec(finishing: Bool) -> Bool {
    finishing
}

func resolveFirstLaunchPreviewThemeModeSpec(isSystemDark: Bool) -> Bool {
    isSystemDark
}

func shouldUseFirstLaunchCustomColorHexSpec(dynamicColor: Bool) -> Bool {
    !dynamicColor
}

func shouldRestoreFirstLaunchPagerOnRecomposeSpec() -> Bool {
    true
}

func resolveFirstLaunchInitialStepIndexSpec(saved: Int?) -> Int {
    max(saved ?? 0, 0)
}

func shouldAnimateFirstLaunchIndicatorSpec(reduceMotion: Bool) -> Bool {
    !reduceMotion
}

func resolveFirstLaunchDisplayModeValuesSpec() -> [Int] {
    [0, 1]
}

func resolveFirstLaunchBottomBarLabelModeValuesSpec() -> [Int] {
    [0, 1, 2]
}

func shouldApplyFirstLaunchGlassToBottomBarSpec(liquidGlassEnabled: Bool, bottomBarFloating: Bool) -> Bool {
    liquidGlassEnabled || bottomBarFloating
}

func shouldSkipFirstLaunchOnBackAtFirstStepSpec(stepIndex: Int) -> Bool {
    stepIndex == 0
}

func shouldPersistFirstLaunchDraftOnFinishSpec() -> Bool {
    true
}

func shouldMarkFirstLaunchCompletedSpec(finished: Bool) -> Bool {
    finished
}

func shouldUseFirstLaunchSafeDrawingInsetsSpec() -> Bool {
    true
}

func shouldBlockFirstLaunchBackWhileFinishingSpec(finishing: Bool) -> Bool {
    finishing
}

func resolveFirstLaunchThemeContentWidthMaxDpSpec() -> Float {
    480
}

func shouldScrollFirstLaunchToTopOnStepChangeSpec() -> Bool {
    true
}
func shouldUseFirstLaunchHapticOnStepSpec() -> Bool {
    true
}
func shouldResetFirstLaunchCloseConfirmSpec() -> Bool {
    true
}
func shouldShowFirstLaunchStepIndicatorSpec(stepCount: Int) -> Bool {
    stepCount > 1
}
func resolveFirstLaunchIndicatorCountSpec(stepCount: Int) -> Int {
    max(stepCount, 0)
}
func shouldAllowFirstLaunchCloseWithoutConfirmSpec() -> Bool {
    false
}
func shouldRequestFirstLaunchThemeApplySpec(stepChanged: Bool) -> Bool {
    stepChanged
}
func shouldUseFirstLaunchCrossfadeForPreviewSpec() -> Bool {
    true
}
func shouldKeepFirstLaunchDraftAfterProcessDeathSpec() -> Bool {
    false
}
func shouldUseFirstLaunchAnimatedVisibilityForGlassSpec() -> Bool {
    true
}
func shouldDeferFirstLaunchFinishUntilAnimationEndsSpec() -> Bool {
    false
}
func shouldUseFirstLaunchBackHandlerSpec() -> Bool {
    true
}
func resolveFirstLaunchSmallSpacingDpSpec() -> Float {
    8
}
func resolveFirstLaunchLargeSpacingDpSpec() -> Float {
    16
}
func shouldUseFirstLaunchSystemBarsInsetsSpec() -> Bool {
    true
}
func shouldRequestFirstLaunchFinishOnceSpec() -> Bool {
    true
}
func shouldShowFirstLaunchPreviewSpec() -> Bool {
    true
}
func shouldUseFirstLaunchFocusRequestSpec() -> Bool {
    false
}
func shouldUseFirstLaunchTestTagsSpec() -> Bool {
    true
}
func shouldAllowFirstLaunchDynamicColorSwitchSpec(sdkInt: Int) -> Bool {
    sdkInt >= 31
}
func resolveFirstLaunchTitleResourceForStepSpec(step: String) -> String {
    "w15_onboarding_\(step.lowercased())"
}