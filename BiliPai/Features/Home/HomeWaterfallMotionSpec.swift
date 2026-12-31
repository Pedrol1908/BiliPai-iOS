import Foundation

/// 上游 HomeWaterfallMotionSpec.kt 的 Swift 对照：瀑布流淡入/展开/淡出与横幅入场节奏。
struct HomeMotionSpec: Equatable {
    let durationMillis: Int
    let delayMillis: Int
}

enum HomeWaterfallMotionSpec {
    static func fadeIn(delayMillis: Int) -> HomeMotionSpec { HomeMotionSpec(durationMillis: 280, delayMillis: delayMillis) }
    static func expand(delayMillis: Int) -> HomeMotionSpec { HomeMotionSpec(durationMillis: 420, delayMillis: delayMillis) }
    static func fadeOut() -> HomeMotionSpec { HomeMotionSpec(durationMillis: 120, delayMillis: 0) }
    static func heroBannerEntrance() -> HomeMotionSpec { HomeMotionSpec(durationMillis: 260, delayMillis: 0) }
}
