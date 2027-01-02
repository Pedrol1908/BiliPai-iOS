import Foundation

/// 上游 AmbientFramePolicy.kt 的 Swift 对照：环境光设置/采样尺寸与间隔、像素黑边分析、模糊核与静态帧判定。
struct AmbientSettings: Equatable {
    var enabled: Bool = false
    var strength: Int = 1
    var powerSaving: Bool = false
    var opacity: Float { strength == 0 ? 0.18 : (strength == 2 ? 0.42 : 0.30) }
}

let AMBIENT_ANALYSIS_LONG_EDGE = 96
let AMBIENT_BLUR_RADIUS = 12
private let AMBIENT_BLUR_TWO_SIGMA_SQ: Float = 72

func ambientSampleSize(width: Int, height: Int, longEdge: Int = 96) -> (Int, Int) {
    let w = max(width, 1)
    let h = max(height, 1)
    let edge = max(longEdge, 1)
    if w >= h {
        return (edge, max(Int((Float(edge) * Float(h) / Float(w)).rounded()), 1))
    }
    return (max(Int((Float(edge) * Float(w) / Float(h)).rounded()), 1), edge)
}

func ambientSampleEdge(glass: Bool, glow: Bool, saving: Bool) -> Int {
    (!glass || saving) ? AMBIENT_ANALYSIS_LONG_EDGE : 160
}

func ambientIntervalMs(glow: Bool, saving: Bool, isStatic: Bool, glass: Bool = false, sampleCostMs: Int64 = 0) -> Int64 {
    if glass && !saving && !isStatic { return max(64, sampleCostMs * 2) }
    if !glow { return (saving || isStatic) ? 250 : 125 }
    if isStatic { return saving ? 500 : 250 }
    if saving { return 250 }
    return 125
}

struct AmbientFrameCrop: Equatable {
    var left: Int
    var top: Int
    var right: Int
    var bottom: Int
}

func shouldSampleAmbientFrame(playing: Bool, refreshGeneration: Int, lastRefresh: Int) -> Bool {
    playing || refreshGeneration != lastRefresh
}

func ambientTransitionMs(_ difference: Float) -> Int64 {
    if difference >= 0.22 { return 96 }
    if difference >= 0.08 { return 140 }
    return 180
}

final class AmbientFrameAnalyzer {
    var transitionMs: Int64 = 120
    private var previous: [Int32] = []
    private var unchangedSince: Int64 = -1
    var isStatic: Bool = false
    private var lastDetection: Int64 = -1000
    private var candidate: AmbientFrameCrop? = nil
    private var agreements = 0
    private var crop: AmbientFrameCrop? = nil
    private var horizontal: [Float] = []
    private let kernel: [Float]

    init() {
        var values: [Float] = []
        for i in 0..<(AMBIENT_BLUR_RADIUS * 2 + 1) {
            let d = Float(i - AMBIENT_BLUR_RADIUS)
            values.append(exp(-(d * d) / AMBIENT_BLUR_TWO_SIGMA_SQ))
        }
        let sum = values.reduce(0, +)
        kernel = values.map { $0 / sum }
    }

    func analyze(pixels: [Int32], width: Int, height: Int, now: Int64) -> AmbientFrameCrop {
        if width <= 0 || height <= 0 { return AmbientFrameCrop(left: 0, top: 0, right: width, bottom: height) }
        if previous.count == pixels.count && !pixels.isEmpty {
            var total = 0
            for i in pixels.indices {
                let a = pixels[i]; let b = previous[i]
                total += abs(Int((a >> 16) & 255) - Int((b >> 16) & 255))
                total += abs(Int((a >> 8) & 255) - Int((b >> 8) & 255))
                total += abs(Int(a & 255) - Int(b & 255))
            }
            let difference = Float(total) / Float(pixels.count * 3 * 255)
            transitionMs = ambientTransitionMs(difference)
            if difference < 0.01 {
                if unchangedSince < 0 { unchangedSince = now }
                isStatic = now - unchangedSince >= 3000
            } else {
                unchangedSince = -1
                isStatic = false
            }
        } else {
            previous = Array(repeating: 0, count: pixels.count)
            unchangedSince = -1
            isStatic = false
            crop = nil
            transitionMs = 120
        }
        previous = pixels
        let full = AmbientFrameCrop(left: 0, top: 0, right: width, bottom: height)
        if now - lastDetection >= 1000 {
            lastDetection = now
            func luma(_ x: Int, _ y: Int) -> Int {
                let c = pixels[y * width + x]
                return (Int((c >> 16) & 255) * 54 + Int((c >> 8) & 255) * 183 + Int(c & 255) * 19) / 256
            }
            var center: Int64 = 0
            var count = 0
            let yStart = height / 4
            let yEnd = max(height * 3 / 4, height / 4 + 1)
            let xStart = width / 4
            let xEnd = max(width * 3 / 4, width / 4 + 1)
            for y in yStart..<yEnd { for x in xStart..<xEnd { center += Int64(luma(x, y)); count += 1 } }
            if center / Int64(max(count, 1)) > 24 {
                let existing = crop
                func darkRow(_ y: Int, _ thresholdLuma: Int, _ thresholdRatio: Float) -> Bool {
                    var dark = 0
                    for x in 0..<width { if luma(x, y) <= thresholdLuma { dark += 1 } }
                    return Float(dark) >= Float(width) * thresholdRatio
                }
                func darkColumn(_ x: Int, _ thresholdLuma: Int, _ thresholdRatio: Float) -> Bool {
                    var dark = 0
                    for y in 0..<height { if luma(x, y) <= thresholdLuma { dark += 1 } }
                    return Float(dark) >= Float(height) * thresholdRatio
                }
                var top = 0; var bottom = height; var left = 0; var right = width
                while top < height / 5 {
                    let hold = existing != nil && top < (existing?.top ?? 0)
                    if !darkRow(top, hold ? 18 : 12, hold ? 0.92 : 0.95) { break }
                    top += 1
                }
                while height - bottom < height / 5 {
                    let hold = existing != nil && bottom > (existing?.bottom ?? height)
                    if !darkRow(bottom - 1, hold ? 18 : 12, hold ? 0.92 : 0.95) { break }
                    bottom -= 1
                }
                while left < width / 5 {
                    let hold = existing != nil && left < (existing?.left ?? 0)
                    if !darkColumn(left, hold ? 18 : 12, hold ? 0.92 : 0.95) { break }
                    left += 1
                }
                while width - right < width / 5 {
                    let hold = existing != nil && right > (existing?.right ?? width)
                    if !darkColumn(right - 1, hold ? 18 : 12, hold ? 0.92 : 0.95) { break }
                    right -= 1
                }
                let detected = AmbientFrameCrop(left: left, top: top, right: right, bottom: bottom)
                if detected == candidate { agreements += 1 } else { candidate = detected; agreements = 1 }
                if agreements >= 3 { crop = detected }
            } else {
                candidate = nil
                agreements = 0
            }
        }
        return crop ?? full
    }

    func blur(pixels: [Int32], width: Int, height: Int, crop: AmbientFrameCrop) -> [Int32] {
        if width <= 0 || height <= 0 { return pixels }
        if horizontal.count != pixels.count * 3 { horizontal = Array(repeating: 0, count: pixels.count * 3) }
        let left = crop.left; let right = max(crop.right - 1, crop.left)
        let top = crop.top; let bottom = max(crop.bottom - 1, crop.top)
        for y in 0..<height {
            for x in 0..<width {
                for channel in 0..<3 {
                    var value: Float = 0
                    for k in -AMBIENT_BLUR_RADIUS...AMBIENT_BLUR_RADIUS {
                        let sx = min(max(x + k, left), right)
                        let sy = min(max(y, top), bottom)
                        let pixel = pixels[sy * width + sx]
                        value += Float(Int((pixel >> (channel * 8)) & 255)) * kernel[k + AMBIENT_BLUR_RADIUS]
                    }
                    horizontal[(y * width + x) * 3 + channel] = value
                }
            }
        }
        var output = Array(repeating: Int32(0), count: pixels.count)
        for i in pixels.indices {
            let x = i % width; let y = i / width
            var color: Int32 = -0x1000000
            for channel in 0..<3 {
                var value: Float = 0
                for k in -AMBIENT_BLUR_RADIUS...AMBIENT_BLUR_RADIUS {
                    let sy = min(max(y + k, top), bottom)
                    value += horizontal[(sy * width + x) * 3 + channel] * kernel[k + AMBIENT_BLUR_RADIUS]
                }
                let byte = min(max(Int(value.rounded()), 0), 255)
                color = color | Int32(byte << (channel * 8))
            }
            output[i] = color
        }
        return output
    }
}