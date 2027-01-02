import Foundation

/// 上游 home/components/HomeHeroCarouselImmersive.kt 的 Swift 对照：首页头图轮播沉浸模式（自动播放间隔、拖动暂停、指示器、页数与宽高比例、进入沉浸态门控）。
struct HomeHeroCarouselImmersiveSpec: Equatable {
    var pageCount: Int
    var currentPage: Int
    var autoAdvanceIntervalMs: Int64 = 5000
    var autoAdvancePaused: Bool
    var showsIndicators: Bool
    var isImmersive: Bool
    var aspectRatio: Float
}

func resolveHomeHeroCarouselImmersiveSpec(pageCount: Int, currentPage: Int, autoAdvancePaused: Bool, componentMotionEnabled: Bool, reduceMotion: Bool, aspectRatio: Float) -> HomeHeroCarouselImmersiveSpec {
    let count = max(pageCount, 0)
    let paused = autoAdvancePaused || reduceMotion || !componentMotionEnabled || count <= 1
    return HomeHeroCarouselImmersiveSpec(pageCount: count, currentPage: min(max(currentPage, 0), max(count - 1, 0)), autoAdvancePaused: paused, showsIndicators: count > 1, isImmersive: count > 0, aspectRatio: max(aspectRatio, 0.1))
}

func resolveHomeHeroNextPage(currentPage: Int, pageCount: Int) -> Int {
    guard pageCount > 0 else { return 0 }
    return (min(max(currentPage, 0), pageCount - 1) + 1) % pageCount
}