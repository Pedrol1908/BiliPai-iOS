import Foundation

/// 上游 ChatTimelinePolicy.kt 的 Swift 对照：私信消息 key、已读序号推进与历史/重叠消息合并排序。
struct ChatMessageItem: Equatable {
    var msg_key: Int64 = 0
    var msg_seqno: Int64 = 0
    var sender_uid: Int64 = 0
    var receiver_id: Int64 = 0
    var timestamp: Int64 = 0
    var msg_type: Int = 0
    var msg_source: Int = 0
    var content: String = ""
}

enum ChatTimelinePolicy {
    static func chatMessageKey(_ message: ChatMessageItem) -> String {
        if message.msg_key > 0 { return "key_" + String(message.msg_key) }
        if message.msg_seqno > 0 { return "seq_" + String(message.msg_seqno) }
        return String(message.sender_uid) + "_" + String(message.receiver_id) + "_" + String(message.timestamp) + "_" + String(message.msg_type) + "_" + message.content
    }

    static func resolveChatReadSeqno(messages: [ChatMessageItem], sessionMaxSeqno: Int64 = 0) -> Int64? {
        let maxMessageSeqno = messages.filter { !($0.msg_type == 18 && $0.msg_source == 18) }.map { $0.msg_seqno }.filter { $0 > 0 }.max()
        guard let messageSeqno = maxMessageSeqno else { return nil }
        return max(messageSeqno, sessionMaxSeqno)
    }

    static func mergeChatMessages(existing: [ChatMessageItem], incoming: [ChatMessageItem]) -> [ChatMessageItem] {
        var keys: [String] = []
        var map: [String: ChatMessageItem] = [:]
        for message in existing + incoming {
            let key = chatMessageKey(message)
            if map[key] == nil { keys.append(key) }
            map[key] = message
        }
        let messages = keys.compactMap { map[$0] }
        if messages.allSatisfy({ $0.msg_seqno > 0 }) {
            return messages.sorted { $0.msg_seqno < $1.msg_seqno }
        }
        return messages.sorted { lhs, rhs in
            if lhs.timestamp != rhs.timestamp { return lhs.timestamp < rhs.timestamp }
            return lhs.msg_seqno < rhs.msg_seqno
        }
    }
}