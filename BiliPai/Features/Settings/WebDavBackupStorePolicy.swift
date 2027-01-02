import Foundation

/// 上游 settings/webdav/WebDavBackupStore.kt 的 Swift 对照：WebDAV 备份配置存储（DataStore 名 webdav_backup_prefs、6 个键名、配置默认值、用户名 trim/密码原样/上限 0..100 钳制与归一化委托）。
let WEBDAV_BACKUP_PREFS_NAME = "webdav_backup_prefs"
let WEBDAV_KEY_BASE_URL = "webdav_base_url"
let WEBDAV_KEY_USERNAME = "webdav_username"
let WEBDAV_KEY_PASSWORD = "webdav_password"
let WEBDAV_KEY_REMOTE_DIR = "webdav_remote_dir"
let WEBDAV_KEY_ENABLED = "webdav_enabled"
let WEBDAV_KEY_MAX_REMOTE_BACKUPS = "webdav_max_remote_backups"
let WEBDAV_MAX_REMOTE_BACKUPS_LOWER_BOUND = 0
let WEBDAV_MAX_REMOTE_BACKUPS_UPPER_BOUND = 100

struct WebDavBackupConfigSpec: Equatable {
    var baseUrl: String = ""
    var username: String = ""
    var password: String = ""
    var remoteDir: String? = nil
    var enabled: Bool = false
    var maxRemoteBackups: Int = 0
}

func normalizeWebDavMaxRemoteBackupsSpec(_ value: Int) -> Int {
    min(max(value, WEBDAV_MAX_REMOTE_BACKUPS_LOWER_BOUND), WEBDAV_MAX_REMOTE_BACKUPS_UPPER_BOUND)
}

func normalizeWebDavConfigSpec(_ config: WebDavBackupConfigSpec, normalizeBaseUrl: (String) -> String, normalizeRemoteDir: (String) -> String, defaultRemoteDir: String) -> WebDavBackupConfigSpec {
    var next = config
    next.baseUrl = normalizeBaseUrl(config.baseUrl)
    next.username = config.username.trimmingCharacters(in: .whitespacesAndNewlines)
    next.password = config.password
    next.remoteDir = normalizeRemoteDir(config.remoteDir ?? defaultRemoteDir)
    next.maxRemoteBackups = normalizeWebDavMaxRemoteBackupsSpec(config.maxRemoteBackups)
    return next
}