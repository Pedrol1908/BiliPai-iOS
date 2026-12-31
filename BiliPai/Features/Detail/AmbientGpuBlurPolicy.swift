import Foundation

/// 上游 video/ambient/AmbientGpuBlurPolicy.kt 的 Swift 对照：氛围光晕 GPU 模糊路径的 API 门控、内容区域裁剪钳制、全帧判定与边缘延伸参数。
let AMBIENT_GLOW_BLUR_SIGMA: Float = 6
let AMBIENT_GPU_BLUR_MIN_API = 34
let AMBIENT_GLOW_BLUR_RENDER_NODE_NAME = "ambient_glow_blur"

struct AmbientCrop: Equatable {
    var left: Int
    var top: Int
    var right: Int
    var bottom: Int

    init(left: Int = 0, top: Int = 0, right: Int = 0, bottom: Int = 0) {
        self.left = left
        self.top = top
        self.right = right
        self.bottom = bottom
    }
}

/// 模糊结果边缘向外延伸填满整帧所需参数（letterbox 黑边不参与模糊源）。
struct AmbientEdgeExtendPlan: Equatable {
    let left: Int
    let top: Int
    let right: Int
    let bottom: Int
    let frameWidth: Int
    let frameHeight: Int
    let cropWidth: Int
    let cropHeight: Int
}

struct AmbientBlurPlan: Equatable {
    let left: Int
    let top: Int
    let right: Int
    let bottom: Int
    let cropWidth: Int
    let cropHeight: Int
    let sourceWidth: Int
    let sourceHeight: Int

    var isFullFrame: Bool {
        left == 0 && top == 0 && cropWidth == sourceWidth && cropHeight == sourceHeight
    }

    var region: (x: Int, y: Int, width: Int, height: Int) {
        (left, top, cropWidth, cropHeight)
    }

    var edgeExtend: AmbientEdgeExtendPlan {
        AmbientEdgeExtendPlan(
            left: left, top: top,
            right: sourceWidth - right, bottom: sourceHeight - bottom,
            frameWidth: sourceWidth, frameHeight: sourceHeight,
            cropWidth: cropWidth, cropHeight: cropHeight
        )
    }
}

/// 源宽高无效返回 nil；裁剪边界钳制到源尺寸内且右下不小于左上，裁剪为空返回 nil。
func resolveAmbientBlurPlan(sourceWidth: Int, sourceHeight: Int, crop: AmbientCrop) -> AmbientBlurPlan? {
    guard sourceWidth > 0, sourceHeight > 0 else { return nil }
    let left = min(max(crop.left, 0), sourceWidth)
    let top = min(max(crop.top, 0), sourceHeight)
    let right = min(max(crop.right, left), sourceWidth)
    let bottom = min(max(crop.bottom, top), sourceHeight)
    let cropWidth = right - left
    let cropHeight = bottom - top
    guard cropWidth > 0, cropHeight > 0 else { return nil }
    return AmbientBlurPlan(left: left, top: top, right: right, bottom: bottom, cropWidth: cropWidth, cropHeight: cropHeight, sourceWidth: sourceWidth, sourceHeight: sourceHeight)
}

/// 仅 API 34+ 且存在有效裁剪区域时走 GPU 模糊路径；任何一步失败由调用方锁定回退 CPU 模糊。
func shouldUseAmbientGpuBlur(apiLevel: Int, sourceWidth: Int, sourceHeight: Int, crop: AmbientCrop) -> Bool {
    apiLevel >= AMBIENT_GPU_BLUR_MIN_API && resolveAmbientBlurPlan(sourceWidth: sourceWidth, sourceHeight: sourceHeight, crop: crop) != nil
}