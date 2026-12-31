import Foundation

/// 上游 ListenVideoLayoutPolicy.kt 的 Swift 对照：听视频布局按宽度切换紧凑列表/宽屏网格。
enum ListenVideoLayout: Equatable {
    case compactList, wideGrid
}

enum ListenVideoLayoutPolicy {
    static func resolveLayout(widthDp: Int) -> ListenVideoLayout {
        widthDp >= 600 ? .wideGrid : .compactList
    }
}