import Foundation

/// 上游 plugin/bpx/PluginActivitySheet.kt 的 Swift 对照：插件活动记录 Sheet（监听生命周期日志事件流、中等时间格式、空记录空态）。
struct PluginActivityEntrySpec: Equatable {
    var id: String
    var family: String
    var lifecycle: String
    var change: String
    var timestampMillis: Int64
    var formattedTime: String
}

func resolvePluginActivityTimeStyle() -> String { "MEDIUM_TIME" }

func resolvePluginActivityEntries(events: [(id: String, family: String, lifecycle: String, change: String, timestampMillis: Int64, formattedTime: String)]) -> [PluginActivityEntrySpec] {
    events.map { PluginActivityEntrySpec(id: $0.id, family: $0.family, lifecycle: $0.lifecycle, change: $0.change, timestampMillis: $0.timestampMillis, formattedTime: $0.formattedTime) }
}

func shouldShowPluginActivityEmptyState(eventCount: Int) -> Bool { eventCount == 0 }