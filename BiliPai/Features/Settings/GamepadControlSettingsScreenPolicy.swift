import Foundation

/// 上游 settings/screen/GamepadControlSettingsScreen.kt 的 Swift 对照：手柄控制设置页（配置类 GamepadConfig、引擎 GamepadControlEngine、模式 GamepadControlMode、手柄配置档 GamepadControllerProfile（品牌徽标 controllerProfileBadgeLabel 与显示名 controllerProfileDisplayName 本地化）、光标颜色 GamepadCursorColorStyle 与大小 GamepadCursorSize 显示名、按键槽 GamepadActionSlot/ActionScope 与按键码 GamepadKeyCodes、按键格式化 formatGamepadKeyBadge/formatTriggerPairLabels；自定义绑定/清除/重置/冲突检测（applyCustomBinding/clearCustomBinding/resetCustomBinding/findConflictingSlot/isSlotCustomized/resolveBoundKeyCode）；配置变更落盘并实时通知引擎；界面含控制模式分段、光标预览 Canvas、按键绑定表格行与下拉菜单、冲突确认弹窗、重置为默认确认、底部导航栏内边距；插件内置项 BuiltinPluginIds 门控；状态流 collectAsStateWithLifecycle）。
let GAMEPAD_SETTINGS_PREVIEW_SIZE_DP: Float = 64

enum GamepadControlModeSpec: String {
    case disabled = "DISABLED"
    case pointer = "POINTER"
    case touch = "TOUCH"
}

struct GamepadBindingSlotSpec: Equatable {
    let scopeKey: String
    let slotKey: String
    let boundKeyCode: Int
    let isCustomized: Bool
}

func resolveGamepadModeKeysSpec() -> [String] {
    ["DISABLED", "POINTER", "TOUCH"]
}

func shouldBindGamepadKeySpec(isCapturing: Bool) -> Bool {
    isCapturing
}

func resolveGamepadConflictSlotSpec(conflicts: [String]) -> String? {
    conflicts.first
}

func shouldConfirmGamepadRebindSpec(hasConflict: Bool) -> Bool {
    hasConflict
}

func shouldClearCustomGamepadBindingSpec(isCustomized: Bool) -> Bool {
    isCustomized
}

func shouldResetGamepadBindingsSpec(hasAnyCustomization: Bool) -> Bool {
    hasAnyCustomization
}

func resolveGamepadCursorSizeDisplaySpec(sizeKey: String) -> String {
    sizeKey
}

func resolveGamepadCursorColorDisplaySpec(colorKey: String) -> String {
    colorKey
}

func resolveGamepadProfileBadgeSpec(profileKey: String) -> String {
    profileKey
}

func shouldEnableGamepadCustomizationSpec(modeEnabled: Bool) -> Bool {
    modeEnabled
}

func resolveGamepadBoundKeyDisplaySpec(isCustomized: Bool, defaultLabel: String, customLabel: String) -> String {
    isCustomized ? customLabel : defaultLabel
}

func resolveGamepadTriggerPairLabelsSpec(left: String, right: String) -> String {
    left + "+" + right
}

func shouldPersistGamepadConfigOnChangeSpec(changed: Bool) -> Bool {
    changed
}

func shouldShowGamepadModeDisabledHintSpec(mode: String) -> Bool {
    mode == "DISABLED"
}

func resolveGamepadPreviewSizeDpSpec() -> Float {
    GAMEPAD_SETTINGS_PREVIEW_SIZE_DP
}

func shouldAllowGamepadCaptureTimeoutSpec(captureActiveSeconds: Float) -> Bool {
    captureActiveSeconds >= 5
}

func resolveGamepadDefaultBindingKeyCodeSpec(slotKey: String, defaults: [String: Int]) -> Int {
    defaults[slotKey] ?? 0
}

func shouldUseGamepadDpadDeadzoneSpec() -> Bool {
    true
}

func shouldBlockGamepadSettingsWithoutPluginSpec(pluginEnabled: Bool) -> Bool {
    !pluginEnabled
}

func resolveGamepadSettingsBottomPaddingSpec(navBarBottom: Float) -> Float {
    navBarBottom
}

func shouldAutoRefreshGamepadConnectionSpec(connected: Bool) -> Bool {
    connected
}

func shouldShowGamepadNoControllerHintSpec(controllerCount: Int) -> Bool {
    controllerCount == 0
}

func resolveGamepadScopeKeysSpec() -> [String] {
    ["GLOBAL", "PLAYER", "FEED"]
}

func shouldResetGamepadCaptureOnTimeoutSpec(timedOut: Bool) -> Bool {
    timedOut
}
func shouldUseGamepadActionDialogSpec() -> Bool {
    true
}
func shouldApplyGamepadConflictOverrideSpec(userConfirmed: Bool) -> Bool {
    userConfirmed
}
func shouldNotifyEngineOnGamepadConfigChangeSpec(changed: Bool) -> Bool {
    changed
}
func resolveGamepadSettingsTitleResourceSpec() -> String {
    "gamepad_control_settings_title"
}
func shouldRenderGamepadCursorPreviewSpec(mode: String) -> Bool {
    mode == "POINTER"
}
func shouldShowGamepadResetAllButtonSpec() -> Bool {
    true
}
func shouldDisableGamepadCustomBindingWhileCapturingSpec(isCapturing: Bool) -> Bool {
    isCapturing
}
func shouldEmitGamepadCapturePromptSpec(isCapturing: Bool) -> Bool {
    isCapturing
}
func shouldUseGamepadControllerProfileKeysSpec() -> [String] {
    ["XBOX", "PLAYSTATION", "SWITCH", "GENERIC"]
}
func shouldKeepGamepadSettingsStateAcrossRecomposeSpec() -> Bool {
    true
}
func shouldDismissGamepadDialogOnConfirmSpec() -> Bool {
    true
}
func shouldEnableGamepadCustomizationSlotSpec(slotKey: String) -> Bool {
    !slotKey.isEmpty
}
func resolveGamepadKeyFormatFallbackSpec() -> String {
    "KEY"
}
func shouldResetGamepadCaptureStateOnDisposeSpec() -> Bool {
    true
}
func shouldShowGamepadSensitivitySpec() -> Bool {
    false
}
func shouldHandleGamepadBackWhileCapturingSpec(isCapturing: Bool) -> Bool {
    isCapturing
}
func resolveGamepadSettingsRowsSpec() -> [String] {
    ["mode", "cursorSize", "cursorColor", "profile", "bindings"]
}
func shouldShowGamepadTriggerPairBindingsSpec() -> Bool {
    true
}
func shouldUseGamepadExactTouchTargetsSpec() -> Bool {
    true
}
func shouldClearGamepadConflictStateOnCancelSpec() -> Bool {
    true
}
func resolveGamepadDisplayNameFallbackSpec() -> String {
    "Gamepad"
}
func shouldPersistGamepadCursorSizeSpec() -> Bool {
    true
}
func shouldPersistGamepadCursorColorSpec() -> Bool {
    true
}
func shouldRebindGamepadTriggerPairSpec() -> Bool {
    true
}
func shouldShowGamepadCaptureDialogSpec(isCapturing: Bool) -> Bool {
    isCapturing
}
func shouldDismissGamepadResetDialogSpec(dismissed: Bool) -> Bool {
    dismissed
}
func shouldUseGamepadSettingsScrollableSpec() -> Bool {
    true
}
func shouldApplyGamepadBindingToEngineImmediatelySpec() -> Bool {
    true
}
func shouldValidateGamepadKeyCodeSpec(keyCode: Int) -> Bool {
    keyCode > 0
}
func shouldIgnoreDuplicateGamepadKeyCaptureSpec() -> Bool {
    true
}
func shouldUseGamepadFlowSettingsSpec() -> Bool {
    true
}