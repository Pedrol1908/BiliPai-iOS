import Foundation

/// 上游 VideoFrameAnnotationPolicy.kt 的 Swift 对照：画面批注调色板、指针悬停条件与笔压线宽系数。
struct NormalizedStrokePoint: Equatable { let x: Float; let y: Float; var pressure: Float = 1 }
struct VideoAnnotationStroke: Equatable { let colorArgb: Int; let widthRatio: Float; let points: [NormalizedStrokePoint] }

enum VideoFrameAnnotationPolicy {
    static let palette: [Int] = [0xFFFF3B30, 0xFFFFCC00, 0xFF0A84FF, 0xFFFFFFFF]

    static func shouldActivatePointerHoverPreview(isStylusOrMouse: Bool, isSeekScrubbing: Bool, durationMs: Int64) -> Bool {
        isStylusOrMouse && !isSeekScrubbing && durationMs > 0
    }

    static func resolveStylusStrokeWidthScale(pressure: Float?) -> Float {
        guard let pressure, pressure.isFinite, pressure > 0 else { return 1 }
        return min(max(0.65 + min(max(pressure, 0), 1.2) * 0.75, 0.65), 1.55)
    }

    static func defaultAnnotationColorArgb() -> Int { palette[0] }
}