import Foundation

/// 上游 SubtitleFeaturePolicy.kt 的 Swift 对照：字幕功能总开关。
enum SubtitleFeaturePolicy {
    static let isEnabled = true
    static func isSubtitleFeatureEnabledForUser() -> Bool { isEnabled }
}