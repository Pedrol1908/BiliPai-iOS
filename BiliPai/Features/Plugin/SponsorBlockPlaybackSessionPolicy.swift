import Foundation

/// 上游 plugin/SponsorBlockPlaybackSession.kt 的 Swift 对照：空降播放会话（一次播放的 bvid/cid 重置与跳过历史清空、LOCAL_ONLY 不请求远端、非 REMOTE_ONLY 时本地库/上下文变更才刷新本地片段）。
struct SponsorBlockPlaybackSessionSpec: Equatable {
    var bvid: String
    var cid: Int64
    var remoteSegmentCount: Int
    var localSegmentCount: Int
    var dataSourceMode: String
    var autoSkip: Bool
    var nextSegmentIndex: Int
    var activeSegmentCount: Int
    var skippedIds: [String]
    var lastPositionMs: Int64
    var lastAutoSkipTimeMs: Int64
}

func shouldLoadRemoteSponsorSegments(dataSourceMode: String) -> Bool { dataSourceMode != "LOCAL_ONLY" }

func shouldRefreshLocalSponsorSegments(dataSourceMode: String, libraryRevisionChanged: Bool, videoContextChanged: Bool) -> Bool {
    dataSourceMode != "REMOTE_ONLY" && (libraryRevisionChanged || videoContextChanged)
}

func resolveSponsorBlockSessionLoadSpec(bvid: String, cid: Int64, dataSourceMode: String, autoSkip: Bool, loadedRemoteCount: Int, localCount: Int) -> SponsorBlockPlaybackSessionSpec {
    SponsorBlockPlaybackSessionSpec(bvid: bvid, cid: cid, remoteSegmentCount: dataSourceMode == "LOCAL_ONLY" ? 0 : max(loadedRemoteCount, 0), localSegmentCount: max(localCount, 0), dataSourceMode: dataSourceMode, autoSkip: autoSkip, nextSegmentIndex: 0, activeSegmentCount: 0, skippedIds: [], lastPositionMs: 0, lastAutoSkipTimeMs: 0)
}

func isSponsorSegmentSkippedOnce(_ segmentKey: String, skippedOnceIds: Set<String>) -> Bool { skippedOnceIds.contains(segmentKey) }