import Foundation

/// 上游 DynamicTimePolicy.kt 的 Swift 对照：动态作者时间优先使用时间戳格式化，缺失时回退原始文本。
enum DynamicTimePolicy {
    static func resolveDynamicAuthorTimeText(
        pubTime: String,
        pubTs: Int,
        now: Date = Date(),
        formatter: (Int, Date) -> String = DynamicTimePolicy.formatPublishTime
    ) -> String {
        pubTs > 0 ? formatter(pubTs, now) : pubTime
    }

    static func formatPublishTime(timestampSeconds: Int, now: Date = Date()) -> String {
        let delta = Int(now.timeIntervalSince1970) - timestampSeconds
        if delta < 60 { return "刚刚" }
        if delta < 3600 { return "\(delta / 60)分钟前" }
        if delta < 86400 { return "\(delta / 3600)小时前" }
        return "\(delta / 86400)天前"
    }
}
