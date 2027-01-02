import Foundation

/// 上游 nearby/NearbyDuplexConnection.kt 的 Swift 对照：附近设备双工连接（单一 TLS 流承载双向请求、读循环不等待用户确认/播放器准备、写互斥、超时与关闭清理）。
let NEARBY_DUPLEX_REQUEST_TIMEOUT_MS: Int64 = 15000

struct NearbyDuplexRequestSpec: Equatable {
    var requestId: String
    var senderId: String
    var recipientId: String
    var timeoutMs: Int64 = NEARBY_DUPLEX_REQUEST_TIMEOUT_MS
}

func isValidNearbyDuplexRequest(_ request: NearbyDuplexRequestSpec, ownId: String) -> Bool {
    !request.requestId.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty && !request.senderId.isEmpty && request.recipientId == ownId
}

func shouldBlockNearbyReadLoopForUserConfirmation() -> Bool { false }
func shouldSerializeNearbyDuplexWrites() -> Bool { true }

func resolveNearbyDuplexCloseCleanup(pendingRequestIds: [String], reason: String) -> [(String, String)] {
    pendingRequestIds.map { ($0, reason) }
}

func shouldTimeOutNearbyDuplexRequest(elapsedMs: Int64, timeoutMs: Int64 = NEARBY_DUPLEX_REQUEST_TIMEOUT_MS) -> Bool {
    elapsedMs >= timeoutMs
}