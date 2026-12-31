import Foundation

/// 上游 TodayWatchHistorySource.kt 的 Swift 对照：单账号历史采样缓存（10 分钟 TTL、最多 3 页/20-120 条）。
let TODAY_WATCH_HISTORY_CACHE_TTL_MS: Int64 = 10 * 60 * 1000

struct TodayWatchHistoryCursor: Equatable {
    var max: Int64 = 0
    var view_at: Int64 = 0
    var business: String = ""
}

struct TodayWatchHistoryVideo: Equatable {
    var bvid: String = ""
    var title: String = ""
}

struct TodayWatchHistoryPage: Equatable {
    var list: [TodayWatchHistoryVideo] = []
    var cursor: TodayWatchHistoryCursor? = nil
}

struct TodayWatchHistorySample: Equatable {
    var videos: [TodayWatchHistoryVideo]
    var unavailable: Bool = false
}

final class TodayWatchHistorySource {
    private let loadPage: (Int64, Int64, String) async -> Result<TodayWatchHistoryPage, Error>
    private let nowMillis: () -> Int64
    private var cachedVideos: [TodayWatchHistoryVideo] = []
    private var loadedAtMillis: Int64 = 0
    private var complete: Bool = false

    init(loadPage: @escaping (Int64, Int64, String) async -> Result<TodayWatchHistoryPage, Error>, nowMillis: @escaping () -> Int64 = { Int64(Date().timeIntervalSince1970 * 1000) }) {
        self.loadPage = loadPage
        self.nowMillis = nowMillis
    }

    func clear() {
        cachedVideos = []
        loadedAtMillis = 0
        complete = false
    }

    func load(forceReload: Bool, sampleLimit: Int, ensureCurrent: () async -> Void) async throws -> TodayWatchHistorySample {
        await ensureCurrent()
        let now = nowMillis()
        let limit = min(max(sampleLimit, 20), 120)
        if !forceReload && !cachedVideos.isEmpty && (cachedVideos.count >= limit || complete) && now - loadedAtMillis < TODAY_WATCH_HISTORY_CACHE_TTL_MS {
            return TodayWatchHistorySample(videos: Array(cachedVideos.prefix(limit)))
        }
        var merged: [TodayWatchHistoryVideo] = []
        var maxCursor: Int64 = 0
        var viewAt: Int64 = 0
        var business = ""
        var pages = 0
        var reachedEnd = false
        while merged.count < limit && pages < 3 {
            let result = await loadPage(maxCursor, viewAt, business)
            await ensureCurrent()
            switch result {
            case .failure(let error):
                if error is CancellationError { throw error }
                if pages == 0 {
                    if !cachedVideos.isEmpty { return TodayWatchHistorySample(videos: Array(cachedVideos.prefix(limit)), unavailable: false) }
                    return TodayWatchHistorySample(videos: [], unavailable: true)
                }
                return finalize(merged: merged, now: now, reachedEnd: reachedEnd, limit: limit)
            case .success(let page):
                merged.append(contentsOf: page.list)
                pages += 1
                guard let cursor = page.cursor, cursor.max > 0, !page.list.isEmpty else {
                    reachedEnd = true
                    return finalize(merged: merged, now: now, reachedEnd: reachedEnd, limit: limit)
                }
                maxCursor = cursor.max
                viewAt = cursor.view_at
                business = cursor.business
            }
        }
        return finalize(merged: merged, now: now, reachedEnd: reachedEnd, limit: limit)
    }

    private func finalize(merged: [TodayWatchHistoryVideo], now: Int64, reachedEnd: Bool, limit: Int) -> TodayWatchHistorySample {
        var seen = Set<String>()
        cachedVideos = merged.filter { !$0.bvid.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty }.filter { seen.insert($0.bvid).inserted }
        loadedAtMillis = now
        complete = reachedEnd
        return TodayWatchHistorySample(videos: Array(cachedVideos.prefix(limit)))
    }
}