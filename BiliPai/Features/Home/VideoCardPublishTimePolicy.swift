import Foundation

/// 上游 home/components/cards/VideoCardPublishTimeState.kt 的 Swift 对照：缺失发布时间仅为当前可见视频按需补取（150ms 延迟、2 并发、账号隔离缓存）。
let VIDEO_CARD_PUBLISH_TIME_FETCH_DELAY_NANOS: UInt64 = 150_000_000
let VIDEO_CARD_PUBLISH_TIME_MAX_CONCURRENT_REQUESTS = 2

func canFetchVideoCardPublishTime(contentType: String) -> Bool {
    let trimmed = contentType.trimmingCharacters(in: .whitespacesAndNewlines)
    return trimmed.isEmpty || trimmed == "av"
}

/// 缺失时间只为当前可见视频按需补取；已有 pubdate、已尝试过、或不可见/视觉工作未允许时不再发起。
func shouldFetchVideoCardPublishTime(pubdate: Int64, attempted: Bool, baseAllowed: Bool, imageWorkAllowed: Bool) -> Bool {
    pubdate <= 0 && !attempted && baseAllowed && imageWorkAllowed
}

/// 有接口 pubdate 直接使用；否则优先使用缓存详情发布时间，再回退到本次补取结果。
func resolveVideoCardPublishTime(pubdate: Int64, cachedPubdate: Int64, fetchedPubdate: Int64, enabled: Bool) -> Int64 {
    if !enabled { return 0 }
    if pubdate > 0 { return pubdate }
    if cachedPubdate > 0 { return cachedPubdate }
    return max(fetchedPubdate, 0)
}

struct VideoCardPublishTimeFetchState: Equatable {
    var fetchedPubdate: Int64 = 0
    var attempted: Bool = false

    /// 缓存命中直接写入并标记已尝试；否则标记尝试并采用补取结果（0 表示失败不再重试）。
    mutating func finish(cachedPubdate: Int64, fetchedPubdate: Int64) -> Int64 {
        if cachedPubdate > 0 {
            self.fetchedPubdate = cachedPubdate
            self.attempted = true
            return cachedPubdate
        }
        let resolved = max(fetchedPubdate, 0)
        self.fetchedPubdate = resolved
        self.attempted = true
        return resolved
    }
}