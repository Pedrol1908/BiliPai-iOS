import Foundation

/// 上游 MessageNotificationStateStore.kt 的 Swift 对照：账号通知基线模型与 JSON 持久化（UserDefaults 版等效 DataStore）。
struct AccountNotificationState: Codable, Equatable {
    var initialized: Set<String> = []
    var dynamicProbeBaseline: String? = nil
    var dynamicUpBaselines: [Int64: String] = [:]
    var pendingDynamicIds: [String: Int64] = [:]
    var dynamicRedDotObservedIds: Set<String> = []
    var pendingPrivateSessionKeys: Set<String> = []
    var replyUnreadCount: Int? = nil
    var atUnreadCount: Int? = nil
    var likeUnreadCount: Int? = nil
    var seenSystemCursors: [Int64] = []
    var sessionMsgKeys: [String: Int64] = [:]
    var liveSessions: [Int64: Int64] = [:]

    init() {}

    init(from decoder: Decoder) throws {
        let c = try decoder.container(keyedBy: CodingKeys.self)
        initialized = try c.decodeIfPresent(Set<String>.self, forKey: .initialized) ?? []
        dynamicProbeBaseline = try c.decodeIfPresent(String.self, forKey: .dynamicProbeBaseline)
        dynamicUpBaselines = try c.decodeIfPresent([Int64: String].self, forKey: .dynamicUpBaselines) ?? [:]
        pendingDynamicIds = try c.decodeIfPresent([String: Int64].self, forKey: .pendingDynamicIds) ?? [:]
        dynamicRedDotObservedIds = try c.decodeIfPresent(Set<String>.self, forKey: .dynamicRedDotObservedIds) ?? []
        pendingPrivateSessionKeys = try c.decodeIfPresent(Set<String>.self, forKey: .pendingPrivateSessionKeys) ?? []
        replyUnreadCount = try c.decodeIfPresent(Int.self, forKey: .replyUnreadCount)
        atUnreadCount = try c.decodeIfPresent(Int.self, forKey: .atUnreadCount)
        likeUnreadCount = try c.decodeIfPresent(Int.self, forKey: .likeUnreadCount)
        seenSystemCursors = try c.decodeIfPresent([Int64].self, forKey: .seenSystemCursors) ?? []
        sessionMsgKeys = try c.decodeIfPresent([String: Int64].self, forKey: .sessionMsgKeys) ?? [:]
        liveSessions = try c.decodeIfPresent([Int64: Int64].self, forKey: .liveSessions) ?? [:]
    }
}

final class MessageNotificationStateStore {
    private let defaults: UserDefaults
    private let statesKey = "states_json"
    private let lastCheckMidKey = "last_check_mid"
    private let lastCheckAtKey = "last_check_elapsed_ms"
    private let lastCheckBootKey = "last_check_boot"

    init(suiteName: String = "message_notification_state") {
        self.defaults = UserDefaults(suiteName: suiteName) ?? .standard
    }

    static func decode(_ raw: String?) -> [String: AccountNotificationState] {
        guard let raw, !raw.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty, let data = raw.data(using: .utf8) else { return [:] }
        return (try? JSONDecoder().decode([String: AccountNotificationState].self, from: data)) ?? [:]
    }

    static func encode(_ states: [String: AccountNotificationState]) -> String {
        guard let data = try? JSONEncoder().encode(states), let text = String(data: data, encoding: .utf8) else { return "{}" }
        return text
    }

    func checkedRecently(mid: Int64, nowElapsedMs: Int64, boot: Int64) -> Bool {
        let lastMid = defaults.object(forKey: lastCheckMidKey) as? Int64
        let lastElapsed = defaults.object(forKey: lastCheckAtKey) as? Int64
        let lastBoot = defaults.object(forKey: lastCheckBootKey) as? Int64
        return MessageNotificationPolicy.shouldSkipRecentNotificationCheck(mid: mid, lastMid: lastMid, nowElapsedMs: nowElapsedMs, lastElapsedMs: lastElapsed, boot: boot, lastBoot: lastBoot)
    }

    func markChecked(mid: Int64, nowElapsedMs: Int64, boot: Int64) {
        defaults.set(mid, forKey: lastCheckMidKey)
        defaults.set(nowElapsedMs, forKey: lastCheckAtKey)
        defaults.set(boot, forKey: lastCheckBootKey)
    }

    func getState(mid: Int64) -> AccountNotificationState {
        let states = Self.decode(defaults.string(forKey: statesKey))
        return states[String(mid)] ?? AccountNotificationState()
    }

    func putState(mid: Int64, state: AccountNotificationState) {
        var states = Self.decode(defaults.string(forKey: statesKey))
        states[String(mid)] = state
        defaults.set(Self.encode(states), forKey: statesKey)
    }

    func clearAll() {
        defaults.removeObject(forKey: statesKey)
        defaults.removeObject(forKey: lastCheckMidKey)
        defaults.removeObject(forKey: lastCheckAtKey)
        defaults.removeObject(forKey: lastCheckBootKey)
    }
}