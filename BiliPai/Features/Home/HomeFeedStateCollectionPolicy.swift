import Foundation

/// 上游 home/HomeFeedStateCollection.kt 的 Swift 对照：导航转场期间冻结首页显示状态；恢复时收集最新值不重放中间页；不同源从各自缓存开始。
struct HomeFeedStateCollectionPolicy<T: Equatable> {
    var displayedValue: T
    var updatesAllowed: Bool
    var sourceId: String = ""

    /// 更新被禁止时冻结显示值（生产者仍保留最新值）；允许时采用最新值。
    mutating func receiveLatest(_ latest: T, newSourceId: String? = nil) {
        if let newSourceId = newSourceId, newSourceId != sourceId {
            sourceId = newSourceId
            displayedValue = latest
            return
        }
        if updatesAllowed { displayedValue = latest }
    }
}

struct HomeCategoryContentSummary: Equatable {
    var isLoading: Bool = false
    var videoCount: Int = 0
    var liveRoomCount: Int = 0
}

/// 后台消费者只需要就绪态，不需要每个页面/加载标志/错误更新。
func isHomeChromeContentReady(_ content: HomeCategoryContentSummary) -> Bool {
    !(content.isLoading && content.videoCount == 0 && content.liveRoomCount == 0)
}

func shouldCollectHomeFeedUpdatesDuringNavigation(updatesAllowed: Bool) -> Bool { updatesAllowed }