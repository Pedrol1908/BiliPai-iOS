import Foundation

/// 上游 OnlineCountPolling.kt 的 Swift 对照：在线人数请求可见性过滤与 30 秒轮询。
struct OnlineCountPollingMediaKey: Equatable, Hashable { let bvid: String; let cid: Int64 }
struct OnlineCountRequest: Equatable { let media: OnlineCountPollingMediaKey; let requestToken: Int64 }

enum OnlineCountPolling {
    static let pollIntervalMs: Int64 = 30_000

    static func visibleOnlineCountRequest(request: OnlineCountRequest?, currentSession: OnlineCountRequest, visibleMedia: [OnlineCountPollingMediaKey], isInBackground: Bool) -> OnlineCountRequest? {
        guard let request, request == currentSession, visibleMedia.contains(request.media), !isInBackground, !request.media.bvid.isEmpty, request.media.cid > 0 else { return nil }
        return request
    }

    static func observeOnlineCountRequests(requests: AsyncStream<OnlineCountRequest?>, load: @escaping (OnlineCountRequest) async throws -> String?, onCount: @escaping (OnlineCountRequest, String) -> Void, onFailure: @escaping (Error) -> Void) async {
        for await request in requests {
            guard let request else { continue }
            while !Task.isCancelled {
                do {
                    if let count = try await load(request) { onCount(request, count) }
                } catch {
                    if error is CancellationError { break }
                    onFailure(error)
                }
                do { try await Task.sleep(nanoseconds: UInt64(pollIntervalMs) * 1_000_000) } catch { break }
            }
        }
    }
}