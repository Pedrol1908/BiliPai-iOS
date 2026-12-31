import Foundation

/// 上游 DynamicAccountCachePolicy.kt 的 Swift 对照：动态缓存按账号隔离存储名。
enum DynamicAccountCachePolicy {
    static func storageName(baseName: String, accountMid: Int64?) -> String {
        let account: String
        if let accountMid, accountMid > 0 { account = String(accountMid) } else { account = "guest" }
        return "\(baseName)_\(account)"
    }
}
