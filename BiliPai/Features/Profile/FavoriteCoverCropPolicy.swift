import Foundation

/// 上游 FavoriteCoverCropPolicy.kt 的 Swift 对照：收藏夹封面裁剪变换/裁剪矩形与回填封面优先级。
let FAVORITE_COVER_ASPECT_RATIO: Float = 16.0 / 9.0
let FAVORITE_COVER_MAX_SCALE: Float = 4
let FAVORITE_COVER_MAX_OUTPUT_WIDTH = 1280

struct FavoriteCoverCropTransform: Equatable {
    var scale: Float = 1
    var offsetX: Float = 0
    var offsetY: Float = 0
}

struct FavoriteCoverCropRect: Equatable {
    let left: Int
    let top: Int
    let width: Int
    let height: Int
}

struct FavoriteResourceInfo: Equatable {
    var cover: String = ""
}

struct FavoriteResourceMedia: Equatable {
    var cover: String = ""
}

struct FavoriteResourceData: Equatable {
    var info: FavoriteResourceInfo?
    var medias: [FavoriteResourceMedia]?
}

enum FavoriteCoverCropPolicy {
    static func clampFavoriteCoverCropTransform(transform: FavoriteCoverCropTransform, imageWidth: Int, imageHeight: Int, viewportWidth: Float, viewportHeight: Float) -> FavoriteCoverCropTransform {
        if imageWidth <= 0 || imageHeight <= 0 || viewportWidth <= 0 || viewportHeight <= 0 { return FavoriteCoverCropTransform() }
        let clampedScale = min(max(transform.scale, 1), FAVORITE_COVER_MAX_SCALE)
        let baseScale = max(viewportWidth / Float(imageWidth), viewportHeight / Float(imageHeight))
        let displayWidth = Float(imageWidth) * baseScale * clampedScale
        let displayHeight = Float(imageHeight) * baseScale * clampedScale
        let maxOffsetX = max((displayWidth - viewportWidth) / 2, 0)
        let maxOffsetY = max((displayHeight - viewportHeight) / 2, 0)
        return FavoriteCoverCropTransform(scale: clampedScale, offsetX: min(max(transform.offsetX, -maxOffsetX), maxOffsetX), offsetY: min(max(transform.offsetY, -maxOffsetY), maxOffsetY))
    }

    static func resolveFavoriteCoverCropRect(transform: FavoriteCoverCropTransform, imageWidth: Int, imageHeight: Int, viewportWidth: Float, viewportHeight: Float) -> FavoriteCoverCropRect {
        if imageWidth <= 0 || imageHeight <= 0 { return FavoriteCoverCropRect(left: 0, top: 0, width: 0, height: 0) }
        if viewportWidth <= 0 || viewportHeight <= 0 { return FavoriteCoverCropRect(left: 0, top: 0, width: imageWidth, height: imageHeight) }
        let clamped = clampFavoriteCoverCropTransform(transform: transform, imageWidth: imageWidth, imageHeight: imageHeight, viewportWidth: viewportWidth, viewportHeight: viewportHeight)
        let baseScale = max(viewportWidth / Float(imageWidth), viewportHeight / Float(imageHeight))
        let totalScale = baseScale * clamped.scale
        let displayWidth = Float(imageWidth) * totalScale
        let displayHeight = Float(imageHeight) * totalScale
        let imgLeft = viewportWidth / 2 + clamped.offsetX - displayWidth / 2
        let imgTop = viewportHeight / 2 + clamped.offsetY - displayHeight / 2
        let left = min(max(Int(((-imgLeft) / totalScale).rounded()), 0), max(imageWidth - 1, 0))
        let top = min(max(Int(((-imgTop) / totalScale).rounded()), 0), max(imageHeight - 1, 0))
        let width = min(max(Int((viewportWidth / totalScale).rounded()), 1), max(imageWidth - left, 1))
        let height = min(max(Int((viewportHeight / totalScale).rounded()), 1), max(imageHeight - top, 1))
        return FavoriteCoverCropRect(left: left, top: top, width: width, height: height)
    }

    static func resolveFavoriteFolderCoverFromResourceData(_ data: FavoriteResourceData?) -> String {
        guard let data = data else { return "" }
        let custom = (data.info?.cover ?? "").trimmingCharacters(in: .whitespacesAndNewlines)
        if !custom.isEmpty { return custom }
        if let media = data.medias?.first(where: { !$0.cover.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty }) {
            return media.cover.trimmingCharacters(in: .whitespacesAndNewlines)
        }
        return ""
    }
}