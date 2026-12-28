import Foundation

/// 动态互动用户（适配上游 DynamicReactionApi / DynamicReactionUser）
struct DynamicReactionUser: Identifiable, Hashable {
    var id: String { "\(mid)-\(action)" }
    let mid: Int64
    let name: String
    let face: String
    let action: String
}

struct DynamicReactionPage {
    let title: String
    let users: [DynamicReactionUser]
    let offset: String
    let hasMore: Bool
}