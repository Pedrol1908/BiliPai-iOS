import Foundation

/// 上游 home/HomeCategoryPager.kt 的 Swift 对照：首页分类 Pager 原生手势时把 touchSlop 乘以水平锁定系数，按页 key 隔离状态。
let HOME_PAGER_HORIZONTAL_LOCK_SLOP_MULTIPLIER_VALUE: Float = 1.5

struct HomePagerConfigurationSpec: Equatable {
    var touchSlopPx: Float
    var usesNativeGestures: Bool
    var userScrollEnabled: Bool
    var pageKeyProvider: Bool
}

func resolveHomePagerTouchSlop(baseTouchSlop: Float, useNativeGestures: Bool, multiplier: Float = HOME_PAGER_HORIZONTAL_LOCK_SLOP_MULTIPLIER_VALUE) -> Float {
    if !useNativeGestures { return baseTouchSlop }
    return baseTouchSlop * multiplier
}

func resolveHomePagerConfigurationSpec(baseTouchSlop: Float, useNativeGestures: Bool, userScrollEnabled: Bool, hasPageKeyProvider: Bool) -> HomePagerConfigurationSpec {
    HomePagerConfigurationSpec(touchSlopPx: resolveHomePagerTouchSlop(baseTouchSlop: baseTouchSlop, useNativeGestures: useNativeGestures), usesNativeGestures: useNativeGestures, userScrollEnabled: userScrollEnabled, pageKeyProvider: hasPageKeyProvider)
}

func shouldUseNativeHomePagerGestures(_ useNativeGestures: Bool) -> Bool { useNativeGestures }