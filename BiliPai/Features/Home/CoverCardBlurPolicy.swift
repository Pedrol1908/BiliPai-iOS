import Foundation

/// 上游 home/components/cards/CoverCardBlur.kt 的 Swift 对照：封面高斯模糊采样尺寸、归一化权重与按 alpha 加权的可分离模糊。
let COVER_BLUR_SAMPLE_LONG_EDGE = 36
let COVER_BLUR_KERNEL_RADIUS = 10
let COVER_BLUR_KERNEL_SIGMA: Double = 3.5

func resolveCoverBlurSampleSize(sourceWidth: Int, sourceHeight: Int, longEdge: Int = COVER_BLUR_SAMPLE_LONG_EDGE) -> (width: Int, height: Int) {
    let maxEdge = max(sourceWidth, sourceHeight, 1)
    let scale = Float(longEdge) / Float(maxEdge)
    let width = max(Int((Float(sourceWidth) * scale).rounded()), 1)
    let height = max(Int((Float(sourceHeight) * scale).rounded()), 1)
    return (width, height)
}

let coverBlurGaussianWeights: [Double] = {
    var weights = [Double](repeating: 0, count: COVER_BLUR_KERNEL_RADIUS + 1)
    for distance in 0...COVER_BLUR_KERNEL_RADIUS {
        let d = Double(distance)
        weights[distance] = exp(-(d * d) / (2.0 * COVER_BLUR_KERNEL_SIGMA * COVER_BLUR_KERNEL_SIGMA))
    }
    let total = 2.0 * weights.reduce(0, +) - weights[0]
    return weights.map { $0 / total }
}()

private func coverBlurAlpha(_ pixel: UInt32) -> Double { Double((pixel >> 24) & 0xFF) }
private func coverBlurRed(_ pixel: UInt32) -> Double { Double((pixel >> 16) & 0xFF) }
private func coverBlurGreen(_ pixel: UInt32) -> Double { Double((pixel >> 8) & 0xFF) }
private func coverBlurBlue(_ pixel: UInt32) -> Double { Double(pixel & 0xFF) }

private func blurCoverLines(source: [UInt32], output: inout [UInt32], lineCount: Int, lineLength: Int, lineStep: Int, pixelStep: Int) {
    for line in 0..<lineCount {
        let start = line * lineStep
        for position in 0..<lineLength {
            var opacity = 0.0
            var red = 0.0
            var green = 0.0
            var blue = 0.0
            for offset in -COVER_BLUR_KERNEL_RADIUS...COVER_BLUR_KERNEL_RADIUS {
                let clamped = min(max(position + offset, 0), lineLength - 1)
                let pixel = source[start + clamped * pixelStep]
                let weight = coverBlurGaussianWeights[abs(offset)] * coverBlurAlpha(pixel)
                opacity += weight
                red += coverBlurRed(pixel) * weight
                green += coverBlurGreen(pixel) * weight
                blue += coverBlurBlue(pixel) * weight
            }
            if opacity < 0.5 {
                output[start + position * pixelStep] = 0
            } else {
                let a = UInt32(min(max(opacity.rounded(), 0), 255))
                let r = UInt32(min(max((red / opacity).rounded(), 0), 255))
                let g = UInt32(min(max((green / opacity).rounded(), 0), 255))
                let b = UInt32(min(max((blue / opacity).rounded(), 0), 255))
                output[start + position * pixelStep] = (a << 24) | (r << 16) | (g << 8) | b
            }
        }
    }
}

func blurCoverPixels(_ pixels: [UInt32], width: Int, height: Int) -> [UInt32] {
    if width <= 0 || height <= 0 || pixels.count != width * height { return pixels }
    var horizontal = [UInt32](repeating: 0, count: pixels.count)
    blurCoverLines(source: pixels, output: &horizontal, lineCount: height, lineLength: width, lineStep: width, pixelStep: 1)
    var output = [UInt32](repeating: 0, count: pixels.count)
    blurCoverLines(source: horizontal, output: &output, lineCount: width, lineLength: height, lineStep: 1, pixelStep: width)
    return output
}