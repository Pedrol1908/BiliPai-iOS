import Foundation

/// 上游 settings/backup/AppBackupArchiveEngine.kt 的 Swift 对照：应用备份归档（schema 2、manifest.json、16MiB 单条上限、8 个 shared_prefs/datastore 条目、6 个插件/配置目录与 settings/plugins/personal 三域分类）。
let APP_BACKUP_SCHEMA_VERSION = 2
let APP_BACKUP_MANIFEST_ENTRY = "manifest.json"
let APP_BACKUP_MAX_RESTORE_ENTRY_BYTES: Int64 = 16 * 1024 * 1024
let APP_BACKUP_ENTRY_DATASTORE_SETTINGS = "datastore/settings_prefs.preferences_pb"
let APP_BACKUP_ENTRY_DATASTORE_PLUGIN = "datastore/plugin_prefs.preferences_pb"
let APP_BACKUP_ENTRY_JSON_PLUGIN_XML = "shared_prefs/json_plugins.xml"
let APP_BACKUP_DIR_JSON_PLUGINS = "json_plugins/"
let APP_BACKUP_DIR_BPX_EXTENSIONS = "bpx_extensions/"
let APP_BACKUP_DIR_JS_PLUGIN_RECORDS = "bilipai_js_plugins/installed/"
let APP_BACKUP_DIR_JS_PLUGIN_PACKAGES = "bilipai_js_plugins/packages/"
let APP_BACKUP_DIR_SETTINGS_PROFILES = "files/settings-profiles/"
let APP_BACKUP_DIR_LIQUID_GLASS_PROFILES = "files/liquid-glass-profiles/"

enum AppBackupScopeSpec: String, Equatable, CaseIterable {
    case settings = "settings", plugins = "plugins", personal = "personal"

    var label: String {
        switch self {
        case .settings: return "应用设置与预设"
        case .plugins: return "插件与扩展"
        case .personal: return "纪念与本地偏好"
        }
    }

    var descriptionText: String {
        switch self {
        case .settings: return "外观、播放、手势、弹幕、导航与已保存配置预设"
        case .plugins: return "插件开关、JSON、BPX 和原生 JS 插件与布局预设"
        case .personal: return "完结纪念短评、今日推荐偏好与本地播单状态"
        }
    }
}

func classifyBackupEntryScopeSpec(_ rawEntryName: String) -> AppBackupScopeSpec? {
    let name = rawEntryName.trimmingCharacters(in: .whitespacesAndNewlines)
    if name.hasPrefix("bpx_extensions/") || name.hasPrefix("json_plugins/") || name.hasPrefix("bilipai_js_plugins/") || name == APP_BACKUP_ENTRY_JSON_PLUGIN_XML || name.hasPrefix("shared_prefs/bilipai_js_layout_presets") { return .plugins }
    if name.hasPrefix("datastore/settings") || name.hasPrefix("files/settings-profiles/") || name.hasPrefix("files/liquid-glass-profiles/") { return .settings }
    if name.hasPrefix("shared_prefs/completion_keepsakes") || name.hasPrefix("shared_prefs/today_watch_") || name.hasPrefix("shared_prefs/playlist_manager_state") { return .personal }
    if name == "manifest.json" { return nil }
    return .settings
}

func isAppBackupRestoreEntrySizeAcceptable(_ byteCount: Int64) -> Bool { byteCount >= 0 && byteCount <= APP_BACKUP_MAX_RESTORE_ENTRY_BYTES }

func isValidAppBackupJsPluginPackagePath(_ path: String) -> Bool {
    path.range(of: "^[A-Za-z0-9_.-]{1,64}/plugin\\.js$", options: .regularExpression) != nil
}