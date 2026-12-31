import Foundation

/// 上游 MessageNotificationPolicy.kt 的 Swift 对照：通知轮询节奏、私信会话过滤、已见列表有界合并、动态 ID 比较与近期检查跳过。
enum MessageNotificationMode: Equatable { case powerSaving, moreTimely }

struct MessageNotificationTiming: Equatable {
    let periodicMinutes: Int64
    let residentPollSeconds: Int64
    let requiresBatteryNotLow: Bool
}

let RESIDENT_IDLE_POLL_MS: Int64 = 15 * 60 * 1000
let MAX_DYNAMIC_NOTIFICATION_PREVIEWS = 3
let MAX_DYNAMIC_NOTIFICATION_CONCURRENCY = 16

struct PendingMessageNotification: Equatable {
    let key: String
    let notificationId: Int
    let route: String
    let title: String
    let text: String
    let group: String
    var isGroupSummary: Bool = false
}

enum MessageNotificationPolicy {
    static func resolveMessageNotificationTiming(mode: MessageNotificationMode) -> MessageNotificationTiming {
        switch mode {
        case .powerSaving: return MessageNotificationTiming(periodicMinutes: 30, residentPollSeconds: 120, requiresBatteryNotLow: true)
        case .moreTimely: return MessageNotificationTiming(periodicMinutes: 15, residentPollSeconds: 60, requiresBatteryNotLow: false)
        }
    }

    static func resolveResidentPollDelayMs(mode: MessageNotificationMode, screenOn: Bool, charging: Bool) -> Int64 {
        let base = resolveMessageNotificationTiming(mode: mode).residentPollSeconds * 1000
        return (screenOn || charging) ? base : RESIDENT_IDLE_POLL_MS
    }

    static func sessionNotificationKey(_ session: SessionItem) -> String {
        String(session.talker_id) + "_" + String(session.session_type)
    }

    static func filterNewPrivateSessions(sessions: [SessionItem], selfMid: Int64, knownMsgKeys: [String: Int64]) -> [SessionItem] {
        var seen = Set<String>()
        var result: [SessionItem] = []
        for session in sessions {
            guard let message = session.last_msg else { continue }
            guard session.talker_id > 0, session.unread_count > 0 else { continue }
            guard let msgKey = message.msg_key, msgKey > 0, message.sender_uid != selfMid else { continue }
            let key = sessionNotificationKey(session)
            if knownMsgKeys[key] == msgKey { continue }
            if seen.insert(key).inserted { result.append(session) }
        }
        return result
    }

    static func evictBounded<T: Hashable>(_ items: [T], cap: Int) -> [T] {
        precondition(cap > 0, "cap must be positive")
        var recent = Set<T>()
        var order: [T] = []
        for item in items {
            if recent.contains(item) { order.removeAll { $0 == item } }
            recent.insert(item)
            order.append(item)
            if order.count > cap {
                let oldest = order.removeFirst()
                recent.remove(oldest)
            }
        }
        return order
    }

    static func mergeNotificationSeen<T: Hashable>(seen: [T], newestFirst: [T], cap: Int) -> [T] {
        evictBounded(seen + newestFirst.reversed(), cap: cap)
    }

    /// 动态 ID 为十进制发布时间基线；按长度+字典序比较，避免 Long 溢出。
    static func isNewerDynamicNotificationId(id: String, baseline: String) -> Bool {
        if id.isEmpty { return false }
        if id.count != baseline.count { return id.count > baseline.count }
        return id > baseline
    }

    static func shouldSkipRecentNotificationCheck(mid: Int64, lastMid: Int64?, nowElapsedMs: Int64, lastElapsedMs: Int64?, boot: Int64, lastBoot: Int64?) -> Bool {
        guard mid == lastMid, boot >= 0, boot == lastBoot, let lastElapsedMs else { return false }
        return nowElapsedMs >= lastElapsedMs && nowElapsedMs - lastElapsedMs < 30_000
    }
}