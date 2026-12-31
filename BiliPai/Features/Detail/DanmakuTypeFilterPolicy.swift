import Foundation

/// 上游 DanmakuTypeFilterPolicy.kt 的 Swift 对照：弹幕类型/彩色/特殊弹幕显示过滤。
struct DanmakuTypeFilterSettings: Equatable {
    var allowScroll: Bool = true
    var allowTop: Bool = true
    var allowBottom: Bool = true
    var allowColorful: Bool = true
    var allowSpecial: Bool = true
}

enum DanmakuTypeFilterPolicy {
    private static let whiteRGB = 0x00FFFFFF

    static func isColorfulDanmaku(color: Int, isVipGradualColor: Bool = false) -> Bool {
        if isVipGradualColor { return true }
        return (color & whiteRGB) != whiteRGB
    }

    static func shouldDisplayStandardDanmaku(danmakuType: Int, color: Int, settings: DanmakuTypeFilterSettings, isVipGradualColor: Bool = false, isSelf: Bool = false) -> Bool {
        if isSelf { return true }
        let typeAllowed: Bool
        switch danmakuType {
        case 4: typeAllowed = settings.allowBottom
        case 5: typeAllowed = settings.allowTop
        default: typeAllowed = settings.allowScroll
        }
        if !typeAllowed { return false }
        if !settings.allowColorful && isColorfulDanmaku(color: color, isVipGradualColor: isVipGradualColor) { return false }
        return true
    }

    static func shouldDisplayAdvancedDanmaku(color: Int, settings: DanmakuTypeFilterSettings) -> Bool {
        if !settings.allowSpecial { return false }
        if !settings.allowColorful && isColorfulDanmaku(color: color) { return false }
        return true
    }

    static func shouldDisplayMergedAdvancedDanmaku(content: String, color: Int, settings: DanmakuTypeFilterSettings, isBlocked: Bool) -> Bool {
        if !shouldDisplayAdvancedDanmaku(color: color, settings: settings) { return false }
        return !isBlocked
    }
}