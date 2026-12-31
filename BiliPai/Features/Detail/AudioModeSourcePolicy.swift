import Foundation

/// 上游 AudioModeSourcePolicy.kt 的 Swift 对照：听视频入口首屏内容匹配与在途切歌让路。
enum AudioModeSourcePolicy {
    static func matchesInitialSource(requestedBvid: String, requestedCid: Int64, loadedBvid: String, loadedCid: Int64) -> Bool {
        requestedBvid.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty || (requestedBvid == loadedBvid && (requestedCid <= 0 || requestedCid == loadedCid))
    }

    static func shouldResolveInitialSource(requestedBvid: String, requestedCid: Int64, loadedBvid: String, loadedCid: Int64, entryLoadRequested: Bool, sawLoadingSinceEntry: Bool) -> Bool {
        matchesInitialSource(requestedBvid: requestedBvid, requestedCid: requestedCid, loadedBvid: loadedBvid, loadedCid: loadedCid) || (entryLoadRequested && sawLoadingSinceEntry)
    }

    static func shouldSkipEntryLoadForInFlightSwitch(isLoading: Bool, inFlightBvid: String, requestedBvid: String) -> Bool {
        isLoading && !inFlightBvid.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty && inFlightBvid != requestedBvid
    }
}