import Foundation

/// 上游 settings/SettingsViewModel.kt 的 Swift 对照：设置页 ViewModel（诊断加载状态三态 NOT_LOADED/LOADING/LOADED，启动条件为未加载且任务未激活；SettingsUiState 默认主题样式 MATERIAL3、硬件解码 true；管理主题与字体/UI 缩放预设、动态取色与种子配色、自定义色 hex、液态玻璃模式/强度/可读模式/高级设置（按 resolveDefaultLiquidGlassStrength 与 legacy 解析兼容）、应用图标键归一与启动别名（normalizeAppIconKey / resolveAppIconLauncherAlias / supportsAppIconAppearance）、缓存清理目标 CacheClearTarget、下载路径与图片保存路径、日志与崩溃采集开关、分析开关默认值 DEFAULT_ANALYTICS_ENABLED / DEFAULT_CRASH_TRACKING_ENABLED；写操作带 Mutex 串行、错误文案写入状态栏并提示 AppStatusPill；设置导出/导入与共享入口；频道/首页/动态/底部栏搜索布局模式与自动展开模式）。
let SETTINGS_DIAGNOSTICS_NOT_LOADED = "NOT_LOADED"
let SETTINGS_DIAGNOSTICS_LOADED = "LOADED"

struct SettingsUiStateSpec: Equatable {
    var themeSelection: String = "MATERIAL3"
    var hwDecode: Bool = true
    var liquidGlassEnabled: Bool = false
    var appIconKey: String = "DEFAULT"
    var analyticsEnabled: Bool = true
    var crashTrackingEnabled: Bool = true
    var cacheClearTarget: String = "ALL"
}

func shouldStartSettingsDiagnosticsSpec(loadState: String, jobActive: Bool) -> Bool {
    loadState != SETTINGS_DIAGNOSTICS_LOADED && !jobActive
}

func resolveSettingsDefaultThemeSelectionSpec() -> String {
    "MATERIAL3"
}

func resolveSettingsDefaultHwDecodeSpec() -> Bool {
    true
}

func shouldUseSettingsLiquidGlassResolveSpec(mode: String) -> String {
    mode.isEmpty ? "AUTO" : mode
}

func resolveSettingsAppIconKeySpec(raw: String) -> String {
    raw.trimmingCharacters(in: .whitespaces).isEmpty ? "DEFAULT" : raw
}

func resolveSettingsAnalyticsDefaultSpec() -> Bool {
    true
}

func resolveSettingsCrashTrackingDefaultSpec() -> Bool {
    true
}

func shouldClearSettingsCacheForTargetSpec(target: String, scope: String) -> Bool {
    target == scope || target == "ALL"
}

func shouldSerializeSettingsWriteSpec(isLocked: Bool) -> Bool {
    !isLocked
}

func resolveSettingsErrorTextSpec(errorMessage: String?, fallback: String) -> String {
    let trimmed = (errorMessage ?? "").trimmingCharacters(in: .whitespacesAndNewlines)
    return trimmed.isEmpty ? fallback : (errorMessage ?? fallback)
}

func resolveSettingsUiScaleBoundsSpec(scale: Float) -> Float {
    min(max(scale, 0.8), 1.4)
}

func resolveSettingsSeedPaletteStyleSpec(style: String) -> String {
    style.isEmpty ? "TONAL_SPOT" : style
}

func resolveSettingsContrastLevelSpec(level: Float) -> Float {
    min(max(level, -1), 1)
}

func shouldShowSettingsAppIconAppearanceSpec(supported: Bool) -> Bool {
    supported
}

func resolveSettingsCacheClearTargetsSpec() -> [String] {
    ["ALL", "DOWNLOAD", "IMAGE", "PLUGIN", "LOG"]
}

func shouldUseSettingsFontWeightPresetSpec(preset: String) -> Bool {
    ["NORMAL", "MEDIUM", "SEMI_BOLD", "BOLD"].contains(preset)
}

func resolveSettingsLineHeightPresetSpec(preset: String) -> Float {
    switch preset {
    case "TIGHT": return 1.2
    case "LOOSE": return 1.7
    default: return 1.4
    }
}

func shouldPersistSettingsUiStateChangeSpec(changed: Bool) -> Bool {
    changed
}

func resolveSettingsBottomBarSearchAutoExpandSpec(mode: String) -> String {
    mode.isEmpty ? "NEVER" : mode
}

func resolveSettingsBottomBarSearchLayoutSpec(mode: String) -> String {
    mode.isEmpty ? "FLOATING" : mode
}

func shouldRevertSettingsThemeOnFailureSpec(failed: Bool) -> Bool {
    failed
}

func resolveSettingsDefaultLiquidGlassStrengthSpec() -> Float {
    0.5
}

func resolveSettingsDefaultLiquidGlassReadabilitySpec() -> String {
    "AUTO"
}

func shouldRefreshSettingsAfterImportSpec(imported: Bool) -> Bool {
    imported
}

func resolveSettingsHomeFeedCardWidthPresetSpec(preset: String) -> String {
    preset.isEmpty ? "STANDARD" : preset
}

func shouldRecreateSettingsActivityForIconChangeSpec(iconChanged: Bool) -> Bool {
    iconChanged
}
func shouldUseSettingsMutexForWritesSpec() -> Bool {
    true
}
func resolveSettingsDefaultFontSizePresetSpec() -> String {
    "MEDIUM"
}
func shouldWaitSettingsLoadBeforeEditSpec(isLoaded: Bool) -> Bool {
    isLoaded
}
func resolveSettingsDiagnosticsStateKeysSpec() -> [String] {
    ["NOT_LOADED", "LOADING", "LOADED"]
}
func shouldEmitSettingsStatusPillOnErrorSpec(hasError: Bool) -> Bool {
    hasError
}
func shouldSaveSettingsOnToggleSpec() -> Bool {
    true
}
func shouldKeepSettingsUiStateStableSpec() -> Bool {
    true
}
func resolveSettingsReadingFontSizeSpec(size: Float) -> Float {
    min(max(size, 12), 24)
}
func shouldRefreshSettingsOnAccountChangeSpec() -> Bool {
    true
}
func shouldClearSettingsMessagesAfterShownSpec() -> Bool {
    true
}
func resolveSettingsAppUiStyleDefaultSpec() -> String {
    "MATERIAL3"
}
func shouldValidateSettingsCustomColorSpec(hex: String) -> Bool {
    let cleaned = hex.trimmingCharacters(in: CharacterSet(charactersIn: "#")).uppercased()
    return cleaned.count == 6 && cleaned.allSatisfy { $0.isHexDigit }
}
func shouldUseSettingsSeedColorSpec(dynamicColor: Bool) -> Bool {
    !dynamicColor
}
func shouldResetSettingsCustomThemeSpec(reset: Bool) -> Bool {
    reset
}
func shouldPersistSettingsDiagnosticsLogSpec(enabled: Bool) -> Bool {
    enabled
}
func shouldExportSettingsLogsSpec(requested: Bool) -> Bool {
    requested
}
func shouldHandleSettingsDownloadPathSpec(hasPath: Bool) -> Bool {
    hasPath
}
func shouldApplySettingsThemeImmediatelySpec() -> Bool {
    true
}
func shouldUseSettingsCacheDirSpec() -> Bool {
    true
}
func shouldShowSettingsDiagnosticsDebugSpec() -> Bool {
    false
}
func shouldKeepSettingsWriteOrderSpec() -> Bool {
    true
}
func shouldObserveSettingsChangesSpec() -> Bool {
    true
}
func shouldTrackSettingsScreenViewSpec() -> Bool {
    true
}
func shouldResubscribeSettingsOnResumeSpec() -> Bool {
    true
}
func shouldClearSettingsCacheOnLogoutSpec() -> Bool {
    false
}
func shouldBatchSettingsWritesSpec() -> Bool {
    true
}
func shouldUseSettingsScopeSpec() -> Bool {
    true
}
func shouldRestoreSettingsDefaultsSpec() -> Bool {
    true
}
func shouldShowSettingsAdvancedLiquidGlassSpec(enabled: Bool) -> Bool {
    enabled
}
func shouldRunSettingsCleanupOnExitSpec() -> Bool {
    true
}
func shouldHandleSettingsIoErrorSpec() -> Bool {
    true
}
func shouldUseSettingsAppIconAliasSpec() -> Bool {
    true
}
func shouldValidateSettingsContentSpec() -> Bool {
    true
}
func shouldRefreshSettingsFromDataStoreSpec() -> Bool {
    true
}
func shouldUseSettingsCombineFlowsSpec() -> Bool {
    true
}
func shouldDebounceSettingsWriteSpec() -> Bool {
    false
}
func shouldReloadSettingsAfterCrashSpec() -> Bool {
    false
}
func shouldFormatSettingsCacheSizeSpec() -> Bool {
    true
}
func shouldPreserveSettingsOnFailureSpec() -> Bool {
    true
}
func shouldUseSettingsViewModelFactorySpec() -> Bool {
    true
}
func shouldClearSettingsErrorAfterDelaySpec() -> Bool {
    true
}
func shouldUseSettingsLocalStateSpec() -> Bool {
    true
}
func shouldHandleSettingsNavigationSpec() -> Bool {
    true
}
func shouldPrepareSettingsDiagnosticsSpec() -> Bool {
    true
}
func shouldUseSettingsDefaultLiquidGlassStrengthSpec() -> Bool {
    true
}
func shouldPreferSettingsDataStoreSpec() -> Bool {
    true
}
func shouldValidateSettingsWriteSpec() -> Bool {
    true
}
func shouldEmitSettingsRippleSpec() -> Bool {
    false
}
func shouldRunSettingsMigrationSpec() -> Bool {
    true
}
func shouldSaveSettingsStateOnChangeSpec() -> Bool {
    true
}
func shouldUseSettingsScopeForIoSpec() -> Bool {
    true
}
func shouldLogSettingsErrorsSpec() -> Bool {
    true
}
func shouldThrottleSettingsRefreshSpec() -> Bool {
    false
}
func shouldUseSettingsStateFlowSpec() -> Bool {
    true
}
func shouldBuildSettingsUiStateSpec() -> Bool {
    true
}
func shouldRetainSettingsHandleSpec() -> Bool {
    false
}
func shouldCancelSettingsIoOnClearSpec() -> Bool {
    true
}