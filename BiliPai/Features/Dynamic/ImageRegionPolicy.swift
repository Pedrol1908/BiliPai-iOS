import Foundation

/// 上游 ImageRegionPolicy.kt 的 Swift 对照：只解码视口附近原图区域，网格合并且单块最长边 <= 2048。
struct ImageRegionRequest: Equatable {
    let bounds: CGRect
    let sampleSize: Int
}

enum ImageRegionPolicy {
    static func resolveImageRegionRequest(imageSize: CGSize, viewport: CGSize, displayRect: CGRect?) -> ImageRegionRequest? {
        guard let rect = displayRect,
              rect.width.isFinite, rect.height.isFinite, rect.minX.isFinite, rect.minY.isFinite,
              rect.width > 0, rect.height > 0,
              imageSize.width > 0, imageSize.height > 0,
              viewport.width > 0, viewport.height > 0 else { return nil }
        let pixelsPerSourcePixel = rect.width / imageSize.width
        var sample = 1
        while sample < (1 << 28) && CGFloat(sample * 2) * pixelsPerSourcePixel <= 1 { sample *= 2 }
        let grid = CGFloat(sample) * 128
        func low(_ value: CGFloat, _ limit: Int) -> Int {
            min(max(Int(floor(value / grid) * grid), 0), limit)
        }
        func high(_ value: CGFloat, _ limit: Int) -> Int {
            min(max(Int(ceil(value / grid) * grid), 0), limit)
        }
        let left = low(-rect.minX / pixelsPerSourcePixel, Int(imageSize.width))
        let top = low(-rect.minY / pixelsPerSourcePixel, Int(imageSize.height))
        let right = high((viewport.width - rect.minX) / pixelsPerSourcePixel, Int(imageSize.width))
        let bottom = high((viewport.height - rect.minY) / pixelsPerSourcePixel, Int(imageSize.height))
        if right <= left || bottom <= top { return nil }
        while ceil(max(CGFloat(right - left), CGFloat(bottom - top)) / CGFloat(sample)) > 2048 { sample *= 2 }
        return ImageRegionRequest(bounds: CGRect(x: left, y: top, width: right - left, height: bottom - top), sampleSize: sample)
    }
}