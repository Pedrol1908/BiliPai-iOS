import Foundation

/// 上游 ChatMessageMutationPolicy.kt 的 Swift 对照：本地标记私信撤回状态。
struct PrivateMessageItem: Equatable {
    let msgKey: Int64
    var msgStatus: Int
}

enum ChatMessageMutationPolicy {
    static func markWithdrawn(messages: [PrivateMessageItem], msgKey: Int64) -> [PrivateMessageItem] {
        messages.map { message in
            var copy = message
            if copy.msgKey == msgKey { copy.msgStatus = 1 }
            return copy
        }
    }
}