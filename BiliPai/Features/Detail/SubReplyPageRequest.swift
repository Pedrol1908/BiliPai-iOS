import Foundation

/// 上游 SubReplyPageRequest.kt 的 Swift 对照：楼中楼下一页请求与失败重试请求保留。
struct SubReplyPageRequest: Equatable { let page: Int; let offset: String? }
struct SubReplyUiState: Equatable {
    let page: Int
    let grpcNextOffset: String?
    let error: String?
    let retryRequest: SubReplyPageRequest?
}

enum SubReplyPageRequestPolicy {
    static func resolveNextRequest(state: SubReplyUiState) -> SubReplyPageRequest {
        if state.error != nil {
            if let retry = state.retryRequest { return retry }
            if state.grpcNextOffset == nil || state.grpcNextOffset?.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty == true {
                return SubReplyPageRequest(page: 1, offset: nil)
            }
        }
        return SubReplyPageRequest(page: state.page + 1, offset: state.grpcNextOffset)
    }
}