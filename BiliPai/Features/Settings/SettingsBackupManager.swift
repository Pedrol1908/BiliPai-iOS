import Foundation

extension Notification.Name {
    static let settingsBackupRestored = Notification.Name("bilipai.settingsBackupRestored")
}

/// 设置备份值（把 UserDefaults 中的 Bool/Int/Double/String/Data/[String] 包装为可 JSON 编解码结构）
struct SettingsBackupValue: Codable {
    var boolValue: Bool?
    var intValue: Int?
    var doubleValue: Double?
    var stringValue: String?
    var dataValue: Data?
    var stringsValue: [String]?

    init(boolValue: Bool? = nil, intValue: Int? = nil, doubleValue: Double? = nil, stringValue: String? = nil, dataValue: Data? = nil, stringsValue: [String]? = nil) {
        self.boolValue = boolValue
        self.intValue = intValue
        self.doubleValue = doubleValue
        self.stringValue = stringValue
        self.dataValue = dataValue
        self.stringsValue = stringsValue
    }

    static func make(from any: Any) -> SettingsBackupValue? {
        if let number = any as? NSNumber {
            let objCType = String(cString: number.objCType)
            if objCType == "c" || objCType == "B" {
                return SettingsBackupValue(boolValue: number.boolValue)
            }
            if objCType == "d" || objCType == "f" {
                return SettingsBackupValue(doubleValue: number.doubleValue)
            }
            return SettingsBackupValue(intValue: number.intValue)
        }
        if let text = any as? String { return SettingsBackupValue(stringValue: text) }
        if let data = any as? Data { return SettingsBackupValue(dataValue: data) }
        if let array = any as? [String] { return SettingsBackupValue(stringsValue: array) }
        return nil
    }

    func toAny() -> Any? {
        if let boolValue { return boolValue }
        if let intValue { return intValue }
        if let doubleValue { return doubleValue }
        if let stringValue { return stringValue }
        if let dataValue { return dataValue }
        if let stringsValue { return stringsValue }
        return nil
    }
}

struct SettingsBackupArchive: Codable {
    let schemaVersion: Int
    let createdAt: Date
    let app: String
    let entries: [String: SettingsBackupValue]
}

enum SettingsBackupError: LocalizedError {
    case invalidArchive
    case unsupportedVersion(Int)
    case emptyArchive

    var errorDescription: String? {
        switch self {
        case .invalidArchive: return "备份文件格式无效"
        case .unsupportedVersion(let version): return "不支持的备份版本：\(version)"
        case .emptyArchive: return "备份文件为空"
        }
    }
}

/// 本地设置备份导出/导入（适配上游 AppBackupArchiveEngine 的 iOS 等效实现：仅备份偏好与规则，不包含登录 Cookie/账号资料）
enum SettingsBackupManager {
    static let schemaVersion = APP_BACKUP_SCHEMA_VERSION

    static let fixedKeys: Set<String> = [
        "bilipai.agreed",
        "bilipai.accent.rose", "bilipai.glass", "bilipai.eye", "bilipai.eye.warmth",
        "bilipai.theme.mode", "bilipai.theme.schedule.enabled", "bilipai.theme.schedule.start", "bilipai.theme.schedule.end", "bilipai.font.preset",
        "bilipai.filter.rules.v1", "bilipai.jsplugins.v1", "bilipai.search.history",
        "bilipai.progress.v1", "bilipai.lastPlayback.v1", "bilipai.listen.history.v1", "bilipai.dismissed.videos", "bilipai.speed.options", "bilipai.tabbar.hidden", "bilipai.update.autoCheck", "bilipai.player.fillMode", "bilipai.ai.baseURL", "bilipai.ai.model", "bilipai.ai.systemPrompt", "bilipai.ai.history.v1", "bilipai.cdn.mode"
    ]

    static func isBackupKey(_ key: String) -> Bool {
        if key.hasPrefix("bilipai.cookies") || key.hasPrefix("bilipai.profile") { return false }
        if key.hasPrefix("bilipai.settings.v1") { return true }
        if key.hasPrefix("bilipai.commentBlock.") { return true }
        if key.hasPrefix("bilipai.danmakuFilter.") { return true }
        if key.hasPrefix("bilipai.display.") { return true }
        if key.hasPrefix("bilipai.haptic.") { return true }
        if key.hasPrefix("bilipai.live.danmaku.") { return true }
        if key.hasPrefix("bilipai.subtitle.") { return true }
        if key.hasPrefix("bilipai.playback.") { return true }
        if key.hasPrefix("bilipai.notify.") { return true }
        if key.hasPrefix("bilipai.filter.history.") { return true }
        if key.hasPrefix("bilipai.blockedUp.") { return true }
        if key.hasPrefix("bilipai.download.") { return true }
        if key.hasPrefix("bilipai.privacy.") { return true }
        if key.hasPrefix("bilipai.sleep.") { return true }
        if key.hasPrefix("bilipai.wallpaper.") { return true }
        return fixedKeys.contains(key)
    }

    static func exportData() throws -> Data {
        let defaults = UserDefaults.standard
        var entries: [String: SettingsBackupValue] = [:]
        for (key, value) in defaults.dictionaryRepresentation() where isBackupKey(key) {
            if let encoded = SettingsBackupValue.make(from: value) {
                entries[key] = encoded
            }
        }
        let archive = SettingsBackupArchive(schemaVersion: schemaVersion, createdAt: Date(), app: "BiliPai-iOS", entries: entries)
        let encoder = JSONEncoder()
        encoder.outputFormatting = [.prettyPrinted, .sortedKeys]
        encoder.dateEncodingStrategy = .iso8601
        return try encoder.encode(archive)
    }

    static func inspect(_ data: Data) throws -> SettingsBackupArchive {
        let decoder = JSONDecoder()
        decoder.dateDecodingStrategy = .iso8601
        guard let archive = try? decoder.decode(SettingsBackupArchive.self, from: data) else {
            throw SettingsBackupError.invalidArchive
        }
        guard archive.schemaVersion >= 1 && archive.schemaVersion <= schemaVersion else {
            throw SettingsBackupError.unsupportedVersion(archive.schemaVersion)
        }
        guard !archive.entries.isEmpty else { throw SettingsBackupError.emptyArchive }
        return archive
    }

    @discardableResult
    static func restore(_ data: Data) throws -> Int {
        guard isAppBackupRestoreEntrySizeAcceptable(Int64(data.count)) else { throw SettingsBackupError.invalidArchive }
        let archive = try inspect(data)
        let defaults = UserDefaults.standard
        let existingKeys = defaults.dictionaryRepresentation().keys.filter { isBackupKey($0) }
        for key in existingKeys where archive.entries[key] == nil {
            defaults.removeObject(forKey: key)
        }
        var restored = 0
        for (key, value) in archive.entries where isBackupKey(key) {
            if let any = value.toAny() {
                defaults.set(any, forKey: key)
                restored += 1
            }
        }
        NotificationCenter.default.post(name: .settingsBackupRestored, object: nil)
        return restored
    }

    static func exportFile() throws -> URL {
        let data = try exportData()
        let formatter = DateFormatter()
        formatter.locale = Locale(identifier: "en_US_POSIX")
        formatter.dateFormat = "yyyyMMdd-HHmmss"
        let name = "BiliPai-backup-\(formatter.string(from: Date())).json"
        let url = FileManager.default.temporaryDirectory.appendingPathComponent(name)
        try data.write(to: url, options: .atomic)
        return url
    }
}