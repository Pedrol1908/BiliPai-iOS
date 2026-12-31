import Foundation

/// 上游 SearchEntryMotionPolicy.kt 的 Swift 对照：搜索页进入/退出动效规格。
enum SearchEntryMotionSource: Equatable { case none, bottomBar }
struct SearchEntryMotionSpec: Equatable {
    var durationMillis: Int
    var initialAlpha: Float
    var initialScale: Float
    var initialTranslationYDp: Float
    var transformOriginPivotX: Float
    var transformOriginPivotY: Float
}

enum SearchEntryMotionPolicy {
    static func resolveEntryMotionSpec(source: SearchEntryMotionSource, reducedMotionBudget: Bool) -> SearchEntryMotionSpec? {
        guard source == .bottomBar else { return nil }
        if reducedMotionBudget {
            return SearchEntryMotionSpec(durationMillis: 0, initialAlpha: 1, initialScale: 1, initialTranslationYDp: 0, transformOriginPivotX: 0.88, transformOriginPivotY: 1)
        }
        return SearchEntryMotionSpec(durationMillis: 320, initialAlpha: 0.58, initialScale: 0.88, initialTranslationYDp: 360, transformOriginPivotX: 0.5, transformOriginPivotY: 1)
    }

    static func resolveExitMotionSpec(entrySpec: SearchEntryMotionSpec?, screenHeightDp: Int) -> SearchEntryMotionSpec? {
        guard var spec = entrySpec else { return nil }
        spec.durationMillis = 300
        spec.initialAlpha = 0.16
        spec.initialScale = 0.74
        spec.initialTranslationYDp = Float(max(screenHeightDp - 136, 360))
        spec.transformOriginPivotX = 0.88
        spec.transformOriginPivotY = 1
        return spec
    }
}