import Foundation

/// 上游 CommentArchivePolicy.kt 的 Swift 对照：由已知评论内容身份生成原内容地址。
enum CommentArchivePolicy {
    static func commentArchiveSourceURL(oid: Int64, type: Int) -> String? {
        guard oid > 0 else { return nil }
        switch type {
        case 1: return "https://www.bilibili.com/video/av\(oid)"
        case 12: return "https://www.bilibili.com/read/cv\(oid)"
        case 17: return "https://t.bilibili.com/\(oid)"
        default: return nil
        }
    }
}