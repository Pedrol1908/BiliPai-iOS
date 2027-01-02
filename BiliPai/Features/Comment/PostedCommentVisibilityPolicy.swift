import Foundation

/// 上游 comment/visibility/PostedCommentVisibility.kt 的 Swift 对照：已发布评论可见性检测（按账号/内容/评论 ID 隔离结果；轮询评论欺诈状态；已切账号不复用结果）。
struct PostedCommentResultKey: Hashable {
    var accountMid: Int64
    var oid: Int64
    var type: Int
    var rpid: Int64
}

struct PostedCommentFraudResult: Equatable {
    var key: PostedCommentResultKey
    var message: String
    var fraudStatus: String
}

func shouldPollPostedCommentFraudStatus(rpid: Int64, currentAccountMid: Int64, resultAccountMid: Int64) -> Bool {
    rpid > 0 && currentAccountMid > 0 && currentAccountMid == resultAccountMid
}

func shouldShowPostedCommentFraudDialog(result: PostedCommentFraudResult?, currentAccountMid: Int64) -> Bool {
    guard let result = result else { return false }
    return currentAccountMid > 0 && result.key.accountMid == currentAccountMid && result.fraudStatus != "NORMAL"
}

func shouldKeepPostedCommentResultAfterAccountSwitch(resultAccountMid: Int64, currentAccountMid: Int64) -> Bool {
    resultAccountMid == currentAccountMid
}

func resolvePostedCommentFraudPollAttempts(fraudStatus: String) -> Int {
    fraudStatus == "PENDING" ? 1 : 0
}