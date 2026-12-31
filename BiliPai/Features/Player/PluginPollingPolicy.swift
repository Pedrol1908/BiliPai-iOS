import Foundation

/// 上游 PluginPollingPolicy.kt 的 Swift 对照：插件/统计/CDN 轮询间隔与位置更新节流。
enum PluginPollingPolicy {
    static let pluginPollingIntervalMs: Int64 = 750
    static let playbackSamplingIntervalMs: Int64 = 5_000

    static func resolvePluginPollingIntervalMs(hasPlugins: Bool, isPlaying: Bool) -> Int64? {
        hasPlugins && isPlaying ? pluginPollingIntervalMs : nil
    }

    static func resolvePlaybackSamplingIntervalMs(isPlaying: Bool, isLoading: Bool, analyticsEnabled: Bool, cdnEnabled: Bool) -> Int64? {
        ((isPlaying && analyticsEnabled) || (cdnEnabled && (isPlaying || isLoading))) ? playbackSamplingIntervalMs : nil
    }

    static func shouldDispatchPluginPositionUpdate(lastDispatchedPositionMs: Int64?, currentPositionMs: Int64, minPositionDeltaMs: Int64 = 400) -> Bool {
        guard let previous = lastDispatchedPositionMs else { return true }
        return currentPositionMs < previous || currentPositionMs - previous >= minPositionDeltaMs
    }

    static func runPlaybackTaskLoop(changes: AsyncStream<Void>, pollingIntervalMs: @escaping () -> Int64?, task: @escaping () async -> Void) async {
        var iterator = changes.makeAsyncIterator()
        while !Task.isCancelled {
            await task()
            if let interval = pollingIntervalMs() {
                do { try await Task.sleep(nanoseconds: UInt64(max(interval, 0)) * 1_000_000) } catch { break }
            } else {
                _ = await iterator.next()
            }
        }
    }
}