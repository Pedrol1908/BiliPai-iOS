import Foundation

/// 上游 home/components/HomeHeroCarousel.kt 的 Swift 对照：首页主视觉轮播（卡片共用 videoCardSourceAnchor / videoCardSourceBoundsInRoot 供共享元素转场；封面解码策略取 homeCoverDecodePolicy 且关闭 crossfade 场景按需；按压反馈用 collectIsPressedAsState 与弹簧动画（Spring.DampingRatio/Stiffness）驱动缩放；卡片圆角与形状走 AppShapes/ContainerLevel；播放徽标用 PlayArrow；横向 Pager 使用 AppHorizontalPager（HSPager）与 rememberPagerState，指示点用 CircleShape；图片加载受 LocalPageImageLoadingAllowed 门控，转场受 LocalSharedTransitionEnabled 与 videoCardSourceCaptureEnabled 控制；返回落地风格由 NavigationReturnLandingStyle 决定。
let HOME_HERO_CAROUSEL_DEFAULT_ASPECT_RATIO: Float = 16.0 / 9.0
let HOME_HERO_CAROUSEL_SPRING_DAMPING: Float = 0.8
let HOME_HERO_CAROUSEL_SPRING_STIFFNESS: Float = 380

func resolveHeroCarouselAspectRatioSpec(width: Float, height: Float) -> Float {
    guard width > 0, height > 0 else { return HOME_HERO_CAROUSEL_DEFAULT_ASPECT_RATIO }
    return width / height
}

func shouldUseHeroCarouselPageSnapSpec() -> Bool {
    true
}

func resolveHeroCarouselActiveDotIndexSpec(settledPage: Int, pageCount: Int) -> Int {
    guard pageCount > 0 else { return 0 }
    return min(max(settledPage, 0), pageCount - 1)
}

func shouldShowHeroCarouselIndicatorSpec(pageCount: Int) -> Bool {
    pageCount > 1
}

func shouldUseHeroCarouselSharedTransitionSourceSpec(transitionEnabled: Bool, sharedScopeAvailable: Bool) -> Bool {
    transitionEnabled && sharedScopeAvailable
}

func shouldPauseHeroCarouselAutoPlaySpec(isActive: Bool, isPressed: Bool, isScrolling: Bool) -> Bool {
    !isActive || isPressed || isScrolling
}

func resolveHeroCarouselNextPageSpec(current: Int, pageCount: Int) -> Int {
    guard pageCount > 0 else { return 0 }
    return (current + 1) % pageCount
}

func resolveHeroCarouselPressedScaleSpec(pressed: Bool, reduceMotion: Bool) -> Float {
    if reduceMotion { return 1 }
    return pressed ? 0.97 : 1
}

func shouldAllowHeroCarouselImageLoadingSpec(pageLoadingAllowed: Bool) -> Bool {
    pageLoadingAllowed
}

func resolveHeroCarouselAutoPlayIntervalMsSpec() -> Int {
    5000
}

func shouldShowHeroCarouselTitleSpec(title: String) -> Bool {
    !title.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty
}

func shouldUseHeroCarouselCrossfadeSpec() -> Bool {
    false
}

func resolveHeroCarouselDotSizeDpSpec(active: Bool) -> Float {
    active ? 8 : 6
}

func resolveHeroCarouselCardKeySpec(bvid: String, page: Int) -> String {
    "\(bvid)|\(page)"
}

func shouldCaptureHeroCarouselSourceSpec(captureEnabled: Bool) -> Bool {
    captureEnabled
}

func resolveHeroCarouselReturnLandingStyleSpec(hasSnapshot: Bool) -> String {
    hasSnapshot ? "snapshot" : "fallback"
}

func shouldUseHeroCarouselTestTagSpec() -> Bool {
    true
}

func resolveHeroCarouselContentScaleSpec() -> String {
    "crop"
}

func shouldLoopHeroCarouselSpec(pageCount: Int) -> Bool {
    pageCount > 1
}

func resolveHeroCarouselOverlayScrimAlphaSpec() -> Float {
    0.45
}

func shouldHandleHeroCarouselCombinedClickSpec() -> Bool {
    true
}

func resolveHeroCarouselDurationLabelSpec(durationSec: Int, formatted: String) -> String {
    durationSec > 0 ? formatted : ""
}

func shouldShowHeroCarouselPlayArrowSpec(isVideo: Bool) -> Bool {
    isVideo
}

func resolveHeroCarouselCardCornerRadiusDpSpec() -> Float {
    12
}

func shouldWarmHeroCarouselNextImagesSpec(pageCount: Int) -> Bool {
    pageCount > 1
}

func shouldResetHeroCarouselOnPlaylistChangeSpec(itemCountChanged: Bool) -> Bool {
    itemCountChanged
}

func shouldGateHeroCarouselPlaybackOnVisibilitySpec() -> Bool {
    true
}