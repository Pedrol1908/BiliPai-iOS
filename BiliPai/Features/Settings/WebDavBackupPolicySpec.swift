import Foundation

/// 上游 settings/webdav/WebDavBackupPolicy.kt 的 Swift 对照：WebDAV 备份策略（快照名正则 bilipai-backup-8位日期-6位时间.zip、PROPFIND 块解析、保留预设 5/7/15/30/0 与默认目录 /BiliPai/backups、7 份默认上限、清理按时间后文件名降序截断、目录探测 200/207 存在/404 创建/其余幂等创建并验证、401/403/其它错误文案、XML/URL 归一与 base URL 合法性校验）。
let WEBDAV_SNAPSHOT_NAME_PATTERN = #"^bilipai-backup-[0-9]{8}-[0-9]{6}\.zip$"#
let WEBDAV_RESPONSE_BLOCK_PATTERN = #"<[^>]*:?response[^>]*>(.*?)</[^>]*:?response>"#
let WEBDAV_FILE_TIME_FORMAT = "yyyyMMdd-HHmmss"
let WEBDAV_DEFAULT_REMOTE_DIR_SPEC = "/BiliPai/backups"
let WEBDAV_DEFAULT_MAX_REMOTE_BACKUPS_SPEC = 7
let WEBDAV_RETENTION_PRESETS_SPEC: [Int] = [5, 7, 15, 30, 0]

struct WebDavBackupEntrySpec: Equatable {
    let fileName: String
    let sizeBytes: Int64
    let lastModifiedEpochMs: Int64
}

func isWebDavSnapshotFileNameSpec(_ fileName: String) -> Bool {
    fileName.range(of: WEBDAV_SNAPSHOT_NAME_PATTERN, options: .regularExpression) != nil
}

func selectWebDavBackupsToPruneSpec(entries: [WebDavBackupEntrySpec], maxRetained: Int) -> [WebDavBackupEntrySpec] {
    if maxRetained <= 0 || entries.count <= maxRetained { return [] }
    let sorted = entries.sorted { a, b in
        if a.lastModifiedEpochMs != b.lastModifiedEpochMs { return a.lastModifiedEpochMs > b.lastModifiedEpochMs }
        return a.fileName > b.fileName
    }
    return Array(sorted.dropFirst(maxRetained))
}

func selectLatestWebDavBackupSpec(entries: [WebDavBackupEntrySpec]) -> WebDavBackupEntrySpec? {
    entries.max { a, b in
        if a.lastModifiedEpochMs != b.lastModifiedEpochMs { return a.lastModifiedEpochMs < b.lastModifiedEpochMs }
        return a.fileName < b.fileName
    }
}

func ensureWebDavCollectionUrlSpec(_ url: String) -> String {
    let trimmed = url.trimmingCharacters(in: .whitespacesAndNewlines)
    if trimmed.isEmpty { return trimmed }
    return trimmed.hasSuffix("/") ? trimmed : trimmed + "/"
}

func resolveWebDavDirectoryActionSpec(probeStatus: Int?) -> String {
    guard let status = probeStatus else { return "CREATE_OR_VERIFY" }
    if status == 200 || status == 207 { return "EXISTS" }
    if status == 404 { return "CREATE" }
    return "CREATE_OR_VERIFY"
}

func resolveWebDavDirectoryProbeErrorSpec(probeStatus: Int, url: String) -> String {
    if probeStatus == 401 { return "WebDAV 认证失败(401),请检查用户名/密码: \(url)" }
    if probeStatus == 403 { return "WebDAV 无权限访问该目录(403): \(url)" }
    return "无法访问 WebDAV 目录: HTTP \(probeStatus) (\(url))"
}

func buildWebDavPropfindBodySpec() -> String {
    "<?xml version=\"1.0\" encoding=\"utf-8\"?>\n<d:propfind xmlns:d=\"DAV:\">\n  <d:prop>\n    <d:getlastmodified/>\n    <d:getcontentlength/>\n  </d:prop>\n</d:propfind>"
}

func normalizeWebDavBaseUrlSpec(_ raw: String) -> String {
    let trimmed = raw.trimmingCharacters(in: .whitespacesAndNewlines)
    if trimmed.isEmpty { return "" }
    return trimmed.hasSuffix("/") ? String(trimmed.dropLast()) : trimmed
}

func normalizeWebDavRemoteDirSpec(_ raw: String) -> String {
    let parts = raw.trimmingCharacters(in: .whitespacesAndNewlines)
        .replacingOccurrences(of: "\\", with: "/")
        .components(separatedBy: "/")
        .map { $0.trimmingCharacters(in: .whitespacesAndNewlines) }
        .filter { !$0.isEmpty && $0 != "." && $0 != ".." }
    if parts.isEmpty { return WEBDAV_DEFAULT_REMOTE_DIR_SPEC }
    return "/" + parts.joined(separator: "/")
}

func buildWebDavBackupFileNameSpec(epochMs: Int64) -> String {
    let date = Date(timeIntervalSince1970: Double(epochMs) / 1000.0)
    let formatter = DateFormatter()
    formatter.locale = Locale(identifier: "en_US_POSIX")
    formatter.timeZone = TimeZone(secondsFromGMT: 0)
    formatter.dateFormat = WEBDAV_FILE_TIME_FORMAT
    return "bilipai-backup-\(formatter.string(from: date)).zip"
}

func validWebDavBaseUrlSpec(_ raw: String) -> Bool {
    let trimmed = raw.trimmingCharacters(in: .whitespacesAndNewlines)
    guard let components = URLComponents(string: trimmed), let scheme = components.scheme?.lowercased(), scheme == "http" || scheme == "https", let host = components.host, !host.isEmpty else { return false }
    return components.user == nil && components.password == nil && components.query == nil && components.fragment == nil
}