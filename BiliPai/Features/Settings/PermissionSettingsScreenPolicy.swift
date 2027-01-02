import Foundation

/// 上游 settings/screen/PermissionSettingsScreen.kt 的 Swift 对照：权限管理页（标题 permission_management_title、返回 common_back、底部取导航栏内边距、外部滚动宿主；权限清单分必要（需检查）与自动授予两组，自动授予组不可点击恒为已授予；网络与网络状态恒授予；通知使用 POST_NOTIFICATIONS；本地网络/投屏项在 API>=37 用 permission_local_network_cast 文案并取 localNetworkRuntimePermissions 首个权限否则兜底 ACCESS_LOCAL_NETWORK，自定义检查 hasRawLocalNetworkAccess 且无运行时权限时视为恒授予；存储写入为 scoped_storage 恒授予；权限状态在 RESUMED 期间于 IO 线程批量计算：恒授予 或 自定义检查 或 checkSelfPermission 通过；点击跳转按文案区分通知设置/实况通知设置/其它进应用设置；分组标题分别为 permission_settings_required_section 与 permission_settings_auto_granted_section，项之间用分割线，状态文案 permission_status_granted / permission_status_not_granted；页首 permission_settings_intro、页尾 permission_settings_footer）。
let PERMISSION_PAGE_TITLE_RESOURCE = "permission_management_title"
let PERMISSION_PAGE_BACK_RESOURCE = "common_back"
let PERMISSION_PAGE_INTRO_RESOURCE = "permission_settings_intro"
let PERMISSION_PAGE_REQUIRED_SECTION = "permission_settings_required_section"
let PERMISSION_PAGE_AUTO_SECTION = "permission_settings_auto_granted_section"
let PERMISSION_PAGE_FOOTER_RESOURCE = "permission_settings_footer"
let PERMISSION_PAGE_GRANTED_RESOURCE = "permission_status_granted"
let PERMISSION_PAGE_DENIED_RESOURCE = "permission_status_not_granted"
let PERMISSION_STORAGE_KEY = "scoped_storage"
let PERMISSION_LOCAL_NETWORK_FALLBACK = "android.permission.ACCESS_LOCAL_NETWORK"
let PERMISSION_LOCAL_NETWORK_CAST_API = 37
let PERMISSION_INTRO_PADDING_H_DP: Float = 16
let PERMISSION_INTRO_PADDING_V_DP: Float = 12
let PERMISSION_FOOTER_TOP_SPACER_DP: Float = 16

struct PermissionEntrySpec: Equatable {
    let nameResource: String
    let permission: String
    let descriptionResource: String
    let isNormal: Bool
    let alwaysGranted: Bool
    let hasCustomCheck: Bool
}

func resolvePermissionLocalNetworkNameResourceSpec(sdkInt: Int) -> String {
    sdkInt >= PERMISSION_LOCAL_NETWORK_CAST_API ? "permission_local_network_cast" : "permission_local_network_dlna"
}

func resolvePermissionLocalNetworkDescResourceSpec(sdkInt: Int) -> String {
    sdkInt >= PERMISSION_LOCAL_NETWORK_CAST_API ? "permission_local_network_cast_description" : "permission_local_network_dlna_description"
}

func resolvePermissionLocalNetworkAlwaysGrantedSpec(runtimePermissionsEmpty: Bool) -> Bool {
    runtimePermissionsEmpty
}

func resolvePermissionEntryGrantedSpec(entry: PermissionEntrySpec, runtimeCheckGranted: Bool, customCheckResult: Bool?) -> Bool {
    if entry.alwaysGranted { return true }
    if let custom = customCheckResult { return custom }
    return runtimeCheckGranted
}

func shouldEvaluatePermissionEntrySpec(isNormal: Bool) -> Bool {
    !isNormal
}

func resolvePermissionSettingsNavigationSpec(entryNameResource: String) -> String {
    if entryNameResource == "permission_notifications" { return "notificationSettings" }
    if entryNameResource == "permission_live_updates" { return "liveUpdateSettings" }
    return "appSettings"
}

func shouldAllowPermissionEntrySettingsClickSpec(isNormal: Bool) -> Bool {
    !isNormal
}

func resolvePermissionAutoGroupGrantedSpec() -> Bool {
    true
}

func resolvePermissionRequiredGroupEntriesSpec(_ entries: [PermissionEntrySpec]) -> [PermissionEntrySpec] {
    entries.filter { !$0.isNormal }
}

func resolvePermissionAutoGroupEntriesSpec(_ entries: [PermissionEntrySpec]) -> [PermissionEntrySpec] {
    entries.filter { $0.isNormal }
}

func resolvePermissionStatusLabelResourceSpec(isGranted: Bool) -> String {
    isGranted ? PERMISSION_PAGE_GRANTED_RESOURCE : PERMISSION_PAGE_DENIED_RESOURCE
}

func resolvePermissionStorageEntrySpec() -> PermissionEntrySpec {
    PermissionEntrySpec(nameResource: "permission_save_images_downloads", permission: PERMISSION_STORAGE_KEY, descriptionResource: "permission_save_images_downloads_description", isNormal: true, alwaysGranted: true, hasCustomCheck: false)
}

func resolvePermissionNotificationEntryPermissionSpec() -> String {
    "android.permission.POST_NOTIFICATIONS"
}

func resolvePermissionDividerVisibilitySpec(index: Int) -> Bool {
    index > 0
}