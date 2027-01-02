import Foundation

/// 上游 video/danmaku/Probe.kt 的 Swift 对照：纯表情弹幕位图缓存（4MB 字节上限 LRU、按表情键复用已光栅化位图、内存回收时清空）。
let PURE_EMOTE_DANMAKU_CACHE_MAX_BYTES: Int = 4 * 1024 * 1024

struct PureEmoteDanmakuCacheSpec: Equatable {
    var maxBytes: Int = PURE_EMOTE_DANMAKU_CACHE_MAX_BYTES
    var cachedEntries: Int
    var cachedBytes: Int
    var clearedOnMemoryTrim: Bool = true
    var cacheOnlyPureEmoteDanmaku: Bool = true
}

func resolvePureEmoteDanmakuCacheSpec(cachedEntries: Int, cachedBytes: Int) -> PureEmoteDanmakuCacheSpec {
    PureEmoteDanmakuCacheSpec(cachedEntries: max(cachedEntries, 0), cachedBytes: max(cachedBytes, 0))
}

func shouldReusePureEmoteBitmap(cachedBytes: Int, newBitmapBytes: Int) -> Bool {
    cachedBytes > 0 && cachedBytes + max(newBitmapBytes, 0) <= PURE_EMOTE_DANMAKU_CACHE_MAX_BYTES
}

func shouldClearPureEmoteCacheOnTrim(memoryTrimmed: Bool) -> Bool { memoryTrimmed }