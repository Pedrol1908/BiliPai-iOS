import Foundation

/// 上游 message/notification/MessageNotificationChecker.kt 的 Swift 对照：消息轮询动态扫描（跳过广告/横幅/类型 0 与 5/空 id、置顶不计 lastRegularId、分页 offset 不推进即报错、仅 IO 错误可重试）。
struct MessageNotificationCheckResultSpec: Equatable {
    var state: String
    var notificationCount: Int
    var shouldRetry: Bool
    var cancelNotificationKeyCount: Int
}

func shouldSkipDynamicNotificationItem(type: String, idStr: String) -> Bool {
    let skippedTypes: Set<String> = ["DYNAMIC_TYPE_AD", "DYNAMIC_TYPE_BANNER", "0", "5"]
    return skippedTypes.contains(type) || idStr.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty
}

func isNewerDynamicNotificationId(_ candidate: String, than baseline: String) -> Bool {
    if baseline.isEmpty { return !candidate.isEmpty }
    let candidateIsNumber = candidate.allSatisfy { $0.isNumber }
    let baselineIsNumber = baseline.allSatisfy { $0.isNumber }
    if candidateIsNumber && baselineIsNumber {
        if candidate.count != baseline.count { return candidate.count > baseline.count }
    }
    return candidate > baseline
}

func isDynamicPinnedTag(_ tagText: String?) -> Bool { tagText == "置顶" }

func shouldFailDynamicPaginationStuck(nextOffset: String, seenOffsets: Set<String>) -> Bool {
    nextOffset.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty || seenOffsets.contains(nextOffset)
}

func shouldRetryMessageNotificationScan(isCancelled: Bool, isSessionChanged: Bool, isIoError: Bool) -> Bool {
    if isCancelled || isSessionChanged { return false }
    return isIoError
}

func resolveMessageNotificationCheckResultSpec(state: String, notificationCount: Int, shouldRetry: Bool, cancelKeys: [String]) -> MessageNotificationCheckResultSpec {
    MessageNotificationCheckResultSpec(state: state, notificationCount: max(notificationCount, 0), shouldRetry: shouldRetry, cancelNotificationKeyCount: cancelKeys.count)
}