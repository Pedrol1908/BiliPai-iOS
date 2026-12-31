import Foundation

/// 上游 DynamicDeferredStartupPolicy.kt 的 Swift 对照：启动占位状态与延迟缓存应用门控。
struct DynamicUiState: Equatable {
    var timelineRequestType: String
    var isLoading: Bool
}

enum DynamicDeferredStartupPolicy {
    static func resolveDynamicFeedRequestType(selectedTab: Int) -> String {
        allDynamicTabSpecs.first(where: { $0.logicalIndex == selectedTab })?.id ?? "all"
    }

    static func createDynamicStartupUiState(selectedTab: Int = 0) -> DynamicUiState {
        DynamicUiState(timelineRequestType: resolveDynamicFeedRequestType(selectedTab: selectedTab), isLoading: true)
    }

    static func shouldApplyDeferredDynamicCache(sameAccount: Bool, requestTokenBeforeRead: Int64?, currentRequestToken: Int64?, hasTimelineItems: Bool) -> Bool {
        sameAccount && requestTokenBeforeRead == nil && currentRequestToken == nil && !hasTimelineItems
    }
}