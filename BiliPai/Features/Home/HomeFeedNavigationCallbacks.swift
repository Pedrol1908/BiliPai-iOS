import Foundation

/// 上游 HomeFeedNavigationCallbacks.kt 的 Swift 对照：首页视频/UP 主/直播点击回调容器。
final class HomeFeedNavigationCallbacks {
    let onVideoClick: (HomeVideoClickRequest, (() -> Void)?) -> Void
    let onUpClick: (Int64) -> Void
    let onLiveClick: (Int64, String, String) -> Void

    init(onVideoClick: @escaping (HomeVideoClickRequest, (() -> Void)?) -> Void, onUpClick: @escaping (Int64) -> Void, onLiveClick: @escaping (Int64, String, String) -> Void) {
        self.onVideoClick = onVideoClick
        self.onUpClick = onUpClick
        self.onLiveClick = onLiveClick
    }
}