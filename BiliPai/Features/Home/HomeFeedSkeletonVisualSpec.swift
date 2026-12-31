import Foundation

/// 上游 HomeFeedSkeletonVisualSpec.kt 的 Swift 对照：首页初始骨架显示条件。
enum HomeFeedSkeletonVisualSpec {
    static func shouldShowHomeInitialSkeleton(isPopularOrLive: Bool, hasVideos: Bool, hasLiveRooms: Bool, error: String?) -> Bool {
        !isPopularOrLive && !hasVideos && !hasLiveRooms && error == nil
    }
}