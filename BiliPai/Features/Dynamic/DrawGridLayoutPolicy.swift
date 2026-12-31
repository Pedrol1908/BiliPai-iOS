import Foundation

/// 上游 DrawGridLayoutPolicy.kt 的 Swift 对照：动态九宫格列数/显示数/单图比例/长图徽标与间距。
enum DrawGridScaleMode: Equatable {
    case fit, crop
}

let DYNAMIC_FEED_PREVIEW_MAX_IMAGES = 9
private let piliPlusDynamicMaxImageRatio: Float = 22.0 / 9.0
private let piliPlusSingleImageWideThreshold: Float = 1.5
private let piliPlusDynamicLongImageThreshold: Float = 2.2

enum DrawGridLayoutPolicy {
    static func shouldShowDrawGridLongImageBadge(width: Int, height: Int) -> Bool {
        if width <= 0 || height <= 0 { return false }
        if width < 100 { return false }
        return Float(height) / Float(width) > piliPlusDynamicLongImageThreshold
    }

    static func resolveSingleImageAspectRatio(width: Int, height: Int) -> Float {
        if width <= 0 || height <= 0 { return 1 }
        let ratio = Float(width) / Float(height)
        return min(max(ratio, 1 / piliPlusDynamicMaxImageRatio), piliPlusDynamicMaxImageRatio)
    }

    static func resolveSingleImageWidthFraction(width: Int, height: Int) -> Float {
        if width <= 0 || height <= 0 { return 2.0 / 3.0 }
        let ratioWh = Float(width) / Float(height)
        let ratioHw = Float(height) / Float(width)
        if ratioWh > piliPlusSingleImageWideThreshold { return 1 }
        if ratioWh >= 1 || (height > width && ratioHw < piliPlusSingleImageWideThreshold) { return 2.0 / 3.0 }
        return 0.5
    }

    static func resolveDrawGridScaleMode(totalImages: Int) -> DrawGridScaleMode {
        totalImages == 1 ? .fit : .crop
    }

    static func resolveDrawGridDisplayCount(totalImages: Int, maxDisplayImages: Int?) -> Int {
        if totalImages <= 0 { return 0 }
        guard let maxDisplayImages = maxDisplayImages else { return totalImages }
        return min(totalImages, max(1, maxDisplayImages))
    }

    static func resolveDrawGridColumnCount(displayCount: Int) -> Int {
        if displayCount <= 1 { return 1 }
        if displayCount <= 4 { return 2 }
        return 3
    }

    static func shouldDrawGridShowMoreBadge(index: Int, displayCount: Int, totalCount: Int) -> Bool {
        index == displayCount - 1 && totalCount > displayCount
    }

    static func resolveDrawGridSpacingDp() -> Int { 5 }
    static func resolveDrawGridCornerRadiusDp() -> Int { 10 }
}