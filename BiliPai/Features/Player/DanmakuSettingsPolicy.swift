import Foundation

/// 上游 DanmakuSettingsPolicy.kt 的 Swift 对照：弹幕默认参数与透明度归一化。
enum DanmakuSettingsPolicy {
    static let minOpacity: Float = 0
    static let maxOpacity: Float = 1.0
    static let defaultOpacity: Float = 0.8
    static let defaultFontScale: Float = 1.0
    static let defaultSpeed: Float = 1.0
    static let defaultDisplayArea: Float = 0.5
    static let defaultFontWeight = 5
    static let defaultStrokeWidth: Float = 1.0
    static let defaultLineHeight: Float = 1.2
    static let defaultScrollDurationSeconds: Float = 8.0
    static let defaultStaticDurationSeconds: Float = 4.0
    static let defaultDuplicateMergeWindowMs = 15_000
    static let defaultDuplicateMergeCountThreshold = 2

    static func normalizeDanmakuOpacity(_ value: Float?) -> Float {
        guard let raw = value, raw.isFinite else { return defaultOpacity }
        return min(max(raw, minOpacity), maxOpacity)
    }
}