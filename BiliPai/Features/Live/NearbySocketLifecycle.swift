import Foundation

/// 上游 NearbySocketLifecycle.kt 的 Swift 对照：阻塞式 TLS 读写不响应协程取消时同步关闭套接字解除阻塞。
func withNearbySocket<Resource: AnyObject, T>(resource: Resource, close: @escaping (Resource) -> Void, block: @escaping () async throws -> T) async throws -> T {
    try await withTaskCancellationHandler {
        defer { close(resource) }
        return try await block()
    } onCancel: {
        close(resource)
    }
}