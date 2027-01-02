import Foundation

/// 上游 live/LiveRoomUpdates.kt 的 Swift 对照：高频列表在自身内容边界订阅；隐藏页只取快照、重新选中从当前 StateFlow 值继续；计数只在数量变化时更新。
struct LiveRoomUpdatesConfig: Equatable {
    var subscribed: Bool = true
    var usesSnapshotWhenHidden: Bool = true
    var countSubscriptionDistinctUntilChanged: Bool = true
}

func resolveLiveRoomUpdatesSubscribed(_ subscribed: Bool) -> Bool { subscribed }

/// 订阅开启时读取实时值（外部 StateFlow）；隐藏时读取当前快照，不触发重组。
func shouldCollectLiveRoomUpdatesContinuously(subscribed: Bool) -> Bool { subscribed }

/// 标签与切换按钮只订阅数量：同数量的列表内容更新不触发计数回调。
func shouldEmitLiveRoomCountUpdate(previousCount: Int, nextCount: Int) -> Bool {
    previousCount != nextCount
}

func resolveLiveRoomCountUpdateInitialValue(_ count: Int) -> Int { max(count, 0) }