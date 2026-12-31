import Foundation

/// 上游 CommentSearchWorkGate.kt 的 Swift 对照：评论搜索窗口拥有补拉许可，隐藏时取消/跳过。
final class CommentSearchWorkGate {
    private var consumers = Set<ObjectIdentifier>()
    var hasConsumers: Bool { !consumers.isEmpty }

    func updateConsumer(owner: AnyObject, active: Bool) {
        let key = ObjectIdentifier(owner)
        if active { consumers.insert(key) } else { consumers.remove(key) }
    }

    func runRequest<T>(_ work: () async throws -> T) async rethrows -> T? {
        guard hasConsumers else { return nil }
        return try await work()
    }
}