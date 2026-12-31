import Foundation

/// 上游 InboxSessionPaginationPolicy.kt 的 Swift 对照：私信会话 key/排序去重/已读回执/游标推进与分页合并。
struct SessionLastMessage: Equatable {
    var msg_key: Int64? = nil
    var msg_seqno: Int64? = nil
    var timestamp: Int64? = nil
    var sender_uid: Int64 = 0
    var msg_type: Int = 0
    var content: String = ""
}

struct SessionItem: Equatable {
    var identity_key: String = ""
    var talker_id: Int64 = 0
    var session_type: Int = 0
    var last_msg: SessionLastMessage? = nil
    var session_ts: Int64 = 0
    var biz: Int = 0
    var status: Int = 0
    var ack_seqno: Int64 = 0
    var unread_count: Int = 0
    var max_seqno: Int64 = 0
    var top_ts: Int64 = 0
}

struct InboxSessionPageMergeResult: Equatable {
    let sessions: [SessionItem]
    let newSessions: [SessionItem]
    let nextEndTs: Int64
    let hasMore: Bool
    let shouldRetryWithOlderCursor: Bool
}

enum InboxSessionPaginationPolicy {
    private static func stableHash(_ text: String) -> Int {
        var hash = 0
        for byte in text.utf8 { hash = (hash &* 31 &+ Int(byte)) & 0x7fffffff }
        return hash
    }

    static func resolveSessionKey(_ session: SessionItem) -> String {
        if !session.identity_key.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty { return session.identity_key }
        if session.talker_id > 0 { return String(session.talker_id) + "_" + String(session.session_type) }
        let lastMessage = session.last_msg
        let fallback: String
        if let key = lastMessage?.msg_key, key > 0 { fallback = "msg_" + String(key) }
        else if let seq = lastMessage?.msg_seqno, seq > 0 { fallback = "seq_" + String(seq) }
        else if session.session_ts > 0 { fallback = "session_ts_" + String(session.session_ts) }
        else if let timestamp = lastMessage?.timestamp, timestamp > 0 { fallback = "time_" + String(timestamp) + "_" + String(lastMessage?.sender_uid ?? 0) + "_" + String(lastMessage?.msg_type ?? 0) }
        else { fallback = "content_" + String(stableHash(lastMessage?.content ?? "")) + "_" + String(session.biz) + "_" + String(session.status) }
        return "invalid_" + String(session.talker_id) + "_" + String(session.session_type) + "_" + fallback
    }

    static func applyReadAck(session: SessionItem, talkerId: Int64, sessionType: Int, ackSeqno: Int64) -> SessionItem {
        if session.talker_id != talkerId || session.session_type != sessionType || ackSeqno <= session.ack_seqno { return session }
        var updated = session
        updated.ack_seqno = ackSeqno
        updated.unread_count = ackSeqno >= session.max_seqno ? 0 : session.unread_count
        return updated
    }

    static func sortSessions(_ sessions: [SessionItem]) -> [SessionItem] {
        sessions.sorted { lhs, rhs in
            if lhs.top_ts != rhs.top_ts { return lhs.top_ts > rhs.top_ts }
            return lhs.session_ts > rhs.session_ts
        }
    }

    static func normalizeSessions(_ sessions: [SessionItem]) -> [SessionItem] {
        var seen = Set<String>()
        return sortSessions(sessions).filter { seen.insert(resolveSessionKey($0)).inserted }
    }

    static func resolveNextEndTs(sessions: [SessionItem], requestedEndTs: Int64 = 0) -> Int64 {
        let normalized = normalizeSessionEndTs(sessions.last?.session_ts ?? 0)
        if normalized <= 0 { return 0 }
        let strictOlderCursor = normalized - 1
        if requestedEndTs > 0 && strictOlderCursor >= requestedEndTs { return max(requestedEndTs - 1, 0) }
        return strictOlderCursor
    }

    static func mergePage(existing: [SessionItem], incoming: [SessionItem], responseHasMore: Bool, requestedEndTs: Int64, canRetryDuplicatePage: Bool = true) -> InboxSessionPageMergeResult {
        let normalizedExisting = normalizeSessions(existing)
        let existingKeys = Set(normalizedExisting.map(resolveSessionKey))
        let newSessions = normalizeSessions(incoming).filter { !existingKeys.contains(resolveSessionKey($0)) }
        let nextEndTs = resolveNextEndTs(sessions: incoming, requestedEndTs: requestedEndTs)
        let canAdvanceCursor = nextEndTs > 0 && nextEndTs != requestedEndTs
        let isDuplicatePage = newSessions.isEmpty && !incoming.isEmpty
        let shouldRetry = canRetryDuplicatePage && responseHasMore && isDuplicatePage && canAdvanceCursor
        let hasMore = responseHasMore && nextEndTs > 0 && (!newSessions.isEmpty || shouldRetry)
        return InboxSessionPageMergeResult(sessions: normalizeSessions(normalizedExisting + newSessions), newSessions: newSessions, nextEndTs: nextEndTs, hasMore: hasMore, shouldRetryWithOlderCursor: shouldRetry)
    }

    private static func normalizeSessionEndTs(_ sessionTs: Int64) -> Int64 {
        if sessionTs <= 0 { return 0 }
        if sessionTs >= 1_000_000_000_000_000 { return sessionTs }
        if sessionTs >= 1_000_000_000_000 { return sessionTs * 1000 }
        return sessionTs * 1_000_000
    }
}