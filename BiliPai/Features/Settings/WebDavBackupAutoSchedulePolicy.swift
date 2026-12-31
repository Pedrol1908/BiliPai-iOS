import Foundation

/// 上游 WebDavBackupAutoSchedulePolicy.kt 的 Swift 对照：自动备份间隔与配置完整性判断。
enum WebDavBackupAutoSchedulePolicy {
    static let autoBackupIntervalHours: Int64 = 24
    static let autoBackupFlexHours: Int64 = 2

    static func isValidBaseURL(_ raw: String) -> Bool {
        let trimmed = raw.trimmingCharacters(in: .whitespacesAndNewlines)
        guard let components = URLComponents(string: trimmed),
              let scheme = components.scheme?.lowercased(),
              scheme == "http" || scheme == "https",
              let host = components.host, !host.isEmpty else { return false }
        return true
    }

    static func isComplete(baseUrl: String, username: String, password: String) -> Bool {
        isValidBaseURL(baseUrl)
            && !username.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty
            && !password.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty
    }

    static func shouldScheduleAutoBackup(enabled: Bool, baseUrl: String, username: String, password: String) -> Bool {
        enabled && isComplete(baseUrl: baseUrl, username: username, password: password)
    }
}
