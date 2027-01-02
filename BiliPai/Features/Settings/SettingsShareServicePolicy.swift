import Foundation

/// 上游 settings/share/SettingsShareService.kt 的 Swift 对照：设置分享服务（默认配置名 w16a_shr_share_subject 兜底「BiliPai 设置分享」、液态玻璃名 w16a_shr_lg_subject 兜底「BiliPai 液态玻璃设置」；内置默认配置资产 default_settings_profile.json、偏好 settings_profile_defaults 与标记 bundled_default_applied_v1；私有键 home_wallpaper_uri 不写入；JSON 格式化 prettyPrint+encodeDefaults+ignoreUnknownKeys；已保存配置目录 files/settings-profiles；同步标记检查 hasBundledDefaultMarker 供启动路径短路；applyBundledDefaultIfNeeded 仅在标记未置且设置存储为空时应用内置配置并排除私有键，标记置位；取消异常继续抛；接口默认实现给出三条不可用文案 w16a_shr_err_save_unavail / w16a_shr_err_rest_unavail / w20_shr_err_del_unavail）。
let SETTINGS_SHARE_DEFAULT_PROFILE_NAME_FALLBACK = "BiliPai 设置分享"
let SETTINGS_SHARE_LIQUID_GLASS_NAME_FALLBACK = "BiliPai 液态玻璃设置"
let SETTINGS_SHARE_DEFAULT_PROFILE_NAME_RESOURCE = "w16a_shr_share_subject"
let SETTINGS_SHARE_LIQUID_GLASS_NAME_RESOURCE = "w16a_shr_lg_subject"
let SETTINGS_SHARE_DEFAULT_ASSET_NAME = "default_settings_profile.json"
let SETTINGS_SHARE_DEFAULT_PREFS_NAME = "settings_profile_defaults"
let SETTINGS_SHARE_DEFAULT_APPLIED_KEY = "bundled_default_applied_v1"
let SETTINGS_SHARE_PRIVATE_DEFAULT_KEYS: [String] = ["home_wallpaper_uri"]
let SETTINGS_SHARE_PROFILES_DIR_NAME = "settings-profiles"
let SETTINGS_SHARE_ERR_SAVE_UNAVAILABLE = "w16a_shr_err_save_unavail"
let SETTINGS_SHARE_ERR_RESTORE_UNAVAILABLE = "w16a_shr_err_rest_unavail"
let SETTINGS_SHARE_ERR_DELETE_UNAVAILABLE = "w20_shr_err_del_unavail"

func resolveSettingsShareProfilesDirPathSpec(filesDir: String) -> String {
    filesDir + "/" + SETTINGS_SHARE_PROFILES_DIR_NAME
}

func shouldApplyBundledDefaultSpec(markerApplied: Bool, dataStoreNonEmpty: Bool) -> Bool {
    !markerApplied && !dataStoreNonEmpty
}

func shouldMarkBundledDefaultAppliedWithoutApplySpec(markerApplied: Bool, dataStoreNonEmpty: Bool) -> Bool {
    !markerApplied && dataStoreNonEmpty
}

func filterPrivateDefaultProfileKeysSpec(_ keys: [String]) -> [String] {
    keys.filter { !SETTINGS_SHARE_PRIVATE_DEFAULT_KEYS.contains($0) }
}

func shouldShortCircuitBundledDefaultByMarkerSpec(markerApplied: Bool) -> Bool {
    markerApplied
}

func resolveSettingsShareJsonOptionsSpec() -> (prettyPrint: Bool, encodeDefaults: Bool, ignoreUnknownKeys: Bool) {
    (true, true, true)
}

func resolveSettingsShareExportDefaultProfileNameSpec() -> String {
    SETTINGS_SHARE_DEFAULT_PROFILE_NAME_FALLBACK
}

func resolveSettingsShareLiquidGlassProfileNameSpec() -> String {
    SETTINGS_SHARE_LIQUID_GLASS_NAME_FALLBACK
}

func resolveSettingsShareListSavedProfilesDefaultSpec() -> [String] {
    []
}

func resolveSettingsShareSaveProfileFailureMessageSpec() -> String {
    "保存配置不可用"
}

func resolveSettingsShareRestoreProfileFailureMessageSpec() -> String {
    "恢复配置不可用"
}

func resolveSettingsShareDeleteProfileFailureMessageSpec() -> String {
    "删除配置不可用"
}

func shouldRethrowSettingsShareCancellationSpec() -> Bool {
    true
}

func shouldIncludeDeviceDebugByDefaultSpec() -> Bool {
    true
}

func resolveSettingsShareExportArtifactNameSpec(profileName: String) -> String {
    profileName
}

func shouldMarkHomeVisualDefaultsAfterBundledApplySpec() -> Bool {
    true
}

func resolveSettingsShareImportUnsupportedDefaultDataSpec() -> String {
    "unsupported"
}