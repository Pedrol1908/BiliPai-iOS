import Foundation

/// 上游 download/OfflineSponsorPlayback.kt 的 Swift 对照：离线 SponsorBlock 片段解析（数据源模式 LOCAL_ONLY/REMOTE_ONLY/BOTH；远端快照仅在同 serverBaseUrl 时采用；跳过目标位置）。
struct OfflineSponsorSegmentSpec: Equatable {
    var uuid: String
    var startMs: Int64
    var endMs: Int64
    var category: String
}

func resolveOfflineSponsorSegments(mode: String, taskSnapshotBaseUrl: String?, configBaseUrl: String, remoteSegments: [OfflineSponsorSegmentSpec], localSegments: [OfflineSponsorSegmentSpec], enabledCategories: Set<String>) -> [OfflineSponsorSegmentSpec] {
    let remoteUsable = taskSnapshotBaseUrl == configBaseUrl && mode != "LOCAL_ONLY"
    let localUsable = mode != "REMOTE_ONLY"
    let source: [OfflineSponsorSegmentSpec]
    if remoteUsable && localUsable { source = remoteSegments + localSegments }
    else if remoteUsable { source = remoteSegments }
    else if localUsable { source = localSegments }
    else { source = [] }
    return source.filter { enabledCategories.contains($0.category) }
}

func resolveOfflineSponsorSkipTargetMs(segment: OfflineSponsorSegmentSpec) -> Int64 { max(segment.endMs, segment.startMs) }

func shouldAutoSkipOfflineSponsorSegment(skipAction: String) -> Bool { skipAction == "AUTO_SKIP" }