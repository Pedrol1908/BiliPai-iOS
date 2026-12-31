import Foundation

/// 上游 HomeHeroCarouselPolicy.kt 的 Swift 对照：首页 Hero 轮播数量/宽高比例/布局/卡片变换与预览透明度。
let HOME_HERO_CAROUSEL_MAX_ITEMS = 8
let HOME_HERO_CAROUSEL_SIDE_PEEK_DP: Float = 0
let HOME_HERO_CAROUSEL_PAGE_SPACING_DP: Float = 0
let HOME_HERO_CAROUSEL_PHONE_ASPECT_RATIO: Float = 16.0 / 9.0
let HOME_HERO_CAROUSEL_TABLET_ASPECT_RATIO: Float = 2
let HOME_HERO_CAROUSEL_WIDE_ASPECT_RATIO: Float = 21.0 / 9.0
let HOME_HERO_CAROUSEL_TABLET_BREAKPOINT_DP: Float = 600
let HOME_HERO_CAROUSEL_WIDE_BREAKPOINT_DP: Float = 840
let HOME_HERO_CAROUSEL_WIDE_MAX_WIDTH_DP: Float = 980

struct HomeHeroCarouselCardTransform: Equatable {
    let rotationY: Float
    let rotationZ: Float
    let scale: Float
    let alpha: Float
    let cameraDistanceMultiplier: Float
    let translationXFraction: Float
    let pivotFractionX: Float
    let zIndex: Float
    let contentParallaxFraction: Float
    let contentScale: Float
    let edgeShadeAlpha: Float
    let edgeShadeStartFromLeft: Bool
}

struct HomeHeroCarouselLayout: Equatable {
    let widthDp: Float
    let heightDp: Float
    let aspectRatio: Float
}

enum HomeHeroCarouselPolicy {
    static func resolveHomeFeedTopPaddingDp(reservedTopPaddingDp: Float, showHeroCarousel: Bool) -> Float {
        max(reservedTopPaddingDp, 0)
    }

    static func resolveHomeHeroCarouselItemOrNull<T>(items: [T], page: Int) -> T? {
        items.indices.contains(page) ? items[page] : nil
    }

    static func resolveHomeHeroCarouselItemKey<T>(items: [T], page: Int, keySelector: (T) -> String) -> String {
        let key = resolveHomeHeroCarouselItemOrNull(items: items, page: page).map(keySelector) ?? ""
        return key.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty ? "hero_" + String(page) : key
    }

    static func selectHomeHeroCarouselItems<T>(items: [T], maxItems: Int = HOME_HERO_CAROUSEL_MAX_ITEMS, eligible: (T) -> Bool = { _ in true }) -> [T] {
        if maxItems <= 0 { return [] }
        return Array(items.filter(eligible).prefix(maxItems))
    }

    static func excludeHomeHeroCarouselItems<T, K: Hashable>(items: [T], carouselItems: [T], keySelector: (T) -> K) -> [T] {
        if carouselItems.isEmpty { return items }
        let keys = Set(carouselItems.map(keySelector))
        return items.filter { !keys.contains(keySelector($0)) }
    }

    static func shouldShowHomeHeroCarousel(enabled: Bool, category: HomeCategory, itemCount: Int) -> Bool {
        enabled && category == .recommend && itemCount > 0
    }

    static func shouldYieldHomeTopPagerToHeroCarousel(heroCarouselPointerActive: Bool) -> Bool { heroCarouselPointerActive }

    static func resolveHomeHeroCarouselAspectRatio(containerWidthDp: Float) -> Float {
        if containerWidthDp >= HOME_HERO_CAROUSEL_WIDE_BREAKPOINT_DP { return HOME_HERO_CAROUSEL_WIDE_ASPECT_RATIO }
        if containerWidthDp >= HOME_HERO_CAROUSEL_TABLET_BREAKPOINT_DP { return HOME_HERO_CAROUSEL_TABLET_ASPECT_RATIO }
        return HOME_HERO_CAROUSEL_PHONE_ASPECT_RATIO
    }

    static func resolveHomeHeroCarouselWidthDp(containerWidthDp: Float) -> Float {
        let available = max(containerWidthDp, 0)
        if available >= HOME_HERO_CAROUSEL_WIDE_BREAKPOINT_DP { return min(available, HOME_HERO_CAROUSEL_WIDE_MAX_WIDTH_DP) }
        return available
    }

    static func resolveHomeHeroCarouselMaxHeightDp(windowWidthDp: Float, windowHeightDp: Float) -> Float? {
        if windowHeightDp <= 0 { return nil }
        let landscape = windowWidthDp > windowHeightDp
        if windowHeightDp < 480 { return min(max(windowHeightDp * 0.40, 132), 188) }
        if landscape { return min(max(windowHeightDp * 0.32, 168), 248) }
        return nil
    }

    static func resolveHomeHeroCarouselLayout(containerWidthDp: Float, windowWidthDp: Float, windowHeightDp: Float) -> HomeHeroCarouselLayout {
        let widthCap = resolveHomeHeroCarouselWidthDp(containerWidthDp: containerWidthDp)
        let aspectRatio = resolveHomeHeroCarouselAspectRatio(containerWidthDp: containerWidthDp)
        let unconstrainedHeight = widthCap / aspectRatio
        let maxHeight = resolveHomeHeroCarouselMaxHeightDp(windowWidthDp: windowWidthDp, windowHeightDp: windowHeightDp)
        if let maxHeight = maxHeight, unconstrainedHeight > maxHeight {
            let height = maxHeight
            let width = min(height * aspectRatio, widthCap)
            return HomeHeroCarouselLayout(widthDp: width, heightDp: height, aspectRatio: aspectRatio)
        }
        return HomeHeroCarouselLayout(widthDp: widthCap, heightDp: unconstrainedHeight, aspectRatio: aspectRatio)
    }

    static func resolveHomeHeroCarouselCardTransform(pageOffset: Float, pressedProgress: Float = 0) -> HomeHeroCarouselCardTransform {
        let clampedOffset = min(max(pageOffset, -1), 1)
        let distance = abs(clampedOffset)
        let baseScale = 1 - distance * 0.10
        let pressMultiplier = 1 - min(max(pressedProgress, 0), 1) * 0.02
        let scale = baseScale * pressMultiplier
        let alpha = max(1 - distance * 0.20, 0.35)
        let rotationY = min(max(-clampedOffset * 26, -40), 40)
        let pivotFractionX: Float
        if clampedOffset < 0 { pivotFractionX = 0 } else if clampedOffset > 0 { pivotFractionX = 1 } else { pivotFractionX = 0.5 }
        let translationXFraction = (clampedOffset == 0 ? 0 : (clampedOffset > 0 ? 1 : -1)) * 0.04 * distance
        let contentParallaxFraction = -clampedOffset * 0.08
        let contentScale = 1 + distance * 0.16
        let edgeShadeAlpha = min(max(distance * 0.25, 0), 0.25)
        let edgeShadeStartFromLeft = clampedOffset < 0
        return HomeHeroCarouselCardTransform(rotationY: rotationY, rotationZ: 0, scale: scale, alpha: alpha, cameraDistanceMultiplier: 10, translationXFraction: translationXFraction, pivotFractionX: pivotFractionX, zIndex: 1 - distance * 0.01, contentParallaxFraction: contentParallaxFraction, contentScale: contentScale, edgeShadeAlpha: edgeShadeAlpha, edgeShadeStartFromLeft: edgeShadeStartFromLeft)
    }

    static func resolveHomeHeroCarouselPreviewAlpha(hasRenderedFirstFrame: Bool) -> Float {
        hasRenderedFirstFrame ? 1 : 0
    }
}