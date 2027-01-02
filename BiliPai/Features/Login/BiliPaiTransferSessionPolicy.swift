import Foundation

/// 上游 login/BiliPaiTransferSession.kt 的 Swift 对照：扫码迁移会话状态（接收/发送模式；等待请求/就绪/信封分片/待确认/完成/失败；取消透传与分片校验）。
enum BiliPaiTransferMode: String, Equatable { case receive = "RECEIVE", send = "SEND" }

enum BiliPaiTransferStateKind: String, Equatable {
    case idle = "IDLE", waitingForRequest = "WAITING_FOR_REQUEST", requestReady = "REQUEST_READY", envelopeReady = "ENVELOPE_READY", awaitingConfirmation = "AWAITING_CONFIRMATION", completed = "COMPLETED", failed = "FAILED"
}

struct BiliPaiTransferSessionSpec: Equatable {
    var mode: BiliPaiTransferMode
    var state: BiliPaiTransferStateKind
    var chunkCount: Int = 0
    var canConfirm: Bool
    var errorMessage: String?
    var preservesCancellation: Bool = true
    var confirmationTimeoutMs: Int64 = 120000
}

func resolveBiliPaiTransferSessionSpec(mode: BiliPaiTransferMode, state: BiliPaiTransferStateKind, chunkCount: Int, errorMessage: String?) -> BiliPaiTransferSessionSpec {
    let trimmed = errorMessage?.trimmingCharacters(in: .whitespacesAndNewlines) ?? ""
    let chunksValid = state != .envelopeReady || chunkCount > 0
    return BiliPaiTransferSessionSpec(mode: mode, state: state, chunkCount: max(chunkCount, 0), canConfirm: state == .awaitingConfirmation && chunksValid && trimmed.isEmpty, errorMessage: trimmed.isEmpty ? nil : trimmed)
}

func shouldPropagateTransferSessionCancellation() -> Bool { true }
func shouldRejectEmptyTransferEnvelopeChunks(state: BiliPaiTransferStateKind, chunkCount: Int) -> Bool { state == .envelopeReady && chunkCount <= 0 }