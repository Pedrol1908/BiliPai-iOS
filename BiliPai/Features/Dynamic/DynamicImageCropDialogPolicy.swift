import Foundation

/// 上游 dynamic/components/DynamicImageCropDialog.kt 的 Swift 对照：动态图片裁剪弹窗（比例选择、裁剪框钳制与最小尺寸、输出尺寸计算、确认/取消与安全区内边距）。
struct DynamicImageCropRectSpec: Equatable { var x: Float; var y: Float; var width: Float; var height: Float }

struct DynamicImageCropDialogSpec: Equatable {
    var imageWidth: Float
    var imageHeight: Float
    var cropRect: DynamicImageCropRectSpec
    var aspectRatio: Float?
    var canConfirm: Bool
    var appliesStatusBarPadding: Bool = true
    var appliesNavigationBarPadding: Bool = true
}

func clampDynamicImageCropRect(_ rect: DynamicImageCropRectSpec, imageWidth: Float, imageHeight: Float, minSize: Float = 32) -> DynamicImageCropRectSpec {
    let w = min(max(rect.width, max(minSize, 0)), max(imageWidth, 0))
    let h = min(max(rect.height, max(minSize, 0)), max(imageHeight, 0))
    let x = min(max(rect.x, 0), max(imageWidth - w, 0))
    let y = min(max(rect.y, 0), max(imageHeight - h, 0))
    return DynamicImageCropRectSpec(x: x, y: y, width: w, height: h)
}

func resolveDynamicImageCropDialogSpec(rect: DynamicImageCropRectSpec, imageWidth: Float, imageHeight: Float, aspectRatio: Float?) -> DynamicImageCropDialogSpec {
    let clamped = clampDynamicImageCropRect(rect, imageWidth: imageWidth, imageHeight: imageHeight)
    let ratioValid = aspectRatio == nil || (aspectRatio ?? 0) > 0
    return DynamicImageCropDialogSpec(imageWidth: max(imageWidth, 0), imageHeight: max(imageHeight, 0), cropRect: clamped, aspectRatio: aspectRatio, canConfirm: ratioValid && clamped.width >= 32 && clamped.height >= 32)
}

func resolveDynamicImageCropOutputSize(cropRect: DynamicImageCropRectSpec, maxEdge: Float = 2048) -> (width: Int, height: Int) {
    let longest = max(cropRect.width, cropRect.height)
    let scale = longest > maxEdge && longest > 0 ? maxEdge / longest : 1
    return (Int((cropRect.width * scale).rounded()), Int((cropRect.height * scale).rounded()))
}