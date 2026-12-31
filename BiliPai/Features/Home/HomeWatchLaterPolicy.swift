import Foundation

/// 上游 HomeWatchLaterPolicy.kt 的 Swift 对照：稍后再看 aid 优先使用有效 aid，否则回退 id。
enum HomeWatchLaterPolicy {
    static func resolveWatchLaterAid(aid: Int64, id: Int64) -> Int64 {
        aid > 0 ? aid : id
    }
}