import Foundation

/// 上游 Anime4KDisplayPolicy.kt 的 Swift 对照：FIT/CROP/STRETCH 显示变换计算。
enum Anime4KDisplayScaleMode: Equatable {
    case fit, crop, stretch
}

struct Anime4KDisplayTransform: Equatable {
    let scaleX: Float
    let scaleY: Float
}

enum Anime4KDisplayPolicy {
    static func resolveAnime4KDisplayTransform(outputWidth: Int, outputHeight: Int, sourceWidth: Int, sourceHeight: Int, scaleMode: Anime4KDisplayScaleMode) -> Anime4KDisplayTransform {
        if scaleMode == .stretch || outputWidth <= 0 || outputHeight <= 0 || sourceWidth <= 0 || sourceHeight <= 0 {
            return Anime4KDisplayTransform(scaleX: 1, scaleY: 1)
        }
        let outputAspectRatio = Float(outputWidth) / Float(outputHeight)
        let sourceAspectRatio = Float(sourceWidth) / Float(sourceHeight)
        if !outputAspectRatio.isFinite || outputAspectRatio <= 0 || !sourceAspectRatio.isFinite || sourceAspectRatio <= 0 {
            return Anime4KDisplayTransform(scaleX: 1, scaleY: 1)
        }
        let outputIsWider = outputAspectRatio > sourceAspectRatio
        switch scaleMode {
        case .fit:
            if outputIsWider { return Anime4KDisplayTransform(scaleX: sourceAspectRatio / outputAspectRatio, scaleY: 1) }
            return Anime4KDisplayTransform(scaleX: 1, scaleY: outputAspectRatio / sourceAspectRatio)
        case .crop:
            if outputIsWider { return Anime4KDisplayTransform(scaleX: 1, scaleY: outputAspectRatio / sourceAspectRatio) }
            return Anime4KDisplayTransform(scaleX: sourceAspectRatio / outputAspectRatio, scaleY: 1)
        case .stretch:
            return Anime4KDisplayTransform(scaleX: 1, scaleY: 1)
        }
    }
}