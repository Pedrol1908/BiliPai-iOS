import Foundation

/// 上游 home/FeedGridColumnPreference.kt 的 Swift 对照：首页网格列数偏好（自定义开关生效、紧凑/宽竖屏/宽横屏作用域判定、按宽度档给列数）。
enum FeedGridColumnScope: String, CaseIterable, Equatable { case compact, widePortrait, wideLandscape }

func resolveFeedGridColumnScope(widthClassIsCompact: Bool, landscape: Bool) -> FeedGridColumnScope {
    if widthClassIsCompact { return .compact }
    return landscape ? .wideLandscape : .widePortrait
}

func resolveEffectiveGridColumnCountCompact(customizationEnabled: Bool, customCount: Int) -> Int {
    customizationEnabled ? min(max(customCount, 2), 6) : 0
}

func resolveFeedGridColumnCount(scope: FeedGridColumnScope, customizationEnabled: Bool, compactCount: Int, widePortraitCount: Int, wideLandscapeCount: Int) -> Int {
    if !customizationEnabled {
        switch scope {
        case .compact: return 2
        case .widePortrait: return 3
        case .wideLandscape: return 4
        }
    }
    switch scope {
    case .compact: return min(max(compactCount, 2), 6)
    case .widePortrait: return min(max(widePortraitCount, 2), 8)
    case .wideLandscape: return min(max(wideLandscapeCount, 2), 8)
    }
}