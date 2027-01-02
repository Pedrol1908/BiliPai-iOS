import Foundation

/// 上游 home/components/LinkedBottomDock.kt 的 Swift 对照：联动底栏（紧凑主页按钮槽位、正在播放槽位宿主与搜索胶囊槽位三段联动，按选中态与播放态显隐）。
struct LinkedBottomDockSpec: Equatable {
    var showsCompactHomeButton: Bool
    var showsNowPlayingSlot: Bool
    var showsSearchCapsule: Bool
    var selectedTabIndex: Int
}

func resolveLinkedBottomDockSpec(selectedTabIndex: Int, hasNowPlaying: Bool, searchExpanded: Bool, compactMode: Bool) -> LinkedBottomDockSpec {
    LinkedBottomDockSpec(showsCompactHomeButton: compactMode, showsNowPlayingSlot: hasNowPlaying && !searchExpanded, showsSearchCapsule: !searchExpanded, selectedTabIndex: max(selectedTabIndex, 0))
}