import Foundation

/// 上游 story/StoryViewModel.kt 的 Swift 对照：刷视频 ViewModel（StoryUiState 默认值、账号作用域键 videoMetadata:recommendation、竖屏比例过滤注入与 startStop/refresh/loadMore/updateCurrent/清理方法语义）。
struct StoryUiStateSpec: Equatable {
    var items: [String] = []
    var isLoading: Bool = false
    var error: String? = nil
    var currentIndex: Int = 0
    var sessionId: Int64 = 0
}

struct StoryFeedSessionWiringSpec: Equatable {
    var loadsStoryFeed: Bool = true
    var loadsHomeFallback: Bool = true
    var usesSharedContinuationStore: Bool = true
    var filtersVerticalItemsByCurrentRatio: Bool = true
    var stopsFeedOnCleared: Bool = true
}

func makeStoryAccountKeySpec(videoMetadataAccountScope: String, recommendationAccountScope: String) -> String {
    "\(videoMetadataAccountScope):\(recommendationAccountScope)"
}

func resolveStoryFeedStartSpec(bvid: String = "", onlyVertical: Bool = false) -> (bvid: String, onlyVertical: Bool) {
    (bvid, onlyVertical)
}

func shouldStopStoryFeedOnClearedSpec() -> Bool { true }