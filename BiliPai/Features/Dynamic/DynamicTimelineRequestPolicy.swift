import Foundation

/// 上游 DynamicTimelineRequestPolicy.kt 的 Swift 对照：仅当请求类型与令牌仍匹配时应用动态时间线结果。
enum DynamicTimelineRequestPolicy {
    static func shouldApplyTimelineFeedResult(currentRequestType: String, requestType: String, activeRequestToken: Int64, requestToken: Int64) -> Bool {
        currentRequestType == requestType && activeRequestToken == requestToken
    }

    static func shouldApplyTimelineFeedResult(activeRequestTokens: [String: Int64], requestType: String, requestToken: Int64) -> Bool {
        activeRequestTokens[requestType] == requestToken
    }
}
