import Foundation

/// 上游 video/ui/components/CompatibleVideoSurface.kt 的 Swift 对照：HDR 输出需求由当前画质与视频 colorTransfer 决定；翻转时按 HDR/普通输出选择 Surface 类型。
struct CompatibleVideoSurfaceState: Equatable {
    var currentQualityId: Int? = nil
    var colorTransfer: Int = 0
}

func requiresHdrSurfaceOutput(currentQualityId: Int?, colorTransfer: Int) -> Bool {
    guard currentQualityId != nil else { return false }
    return colorTransfer == 6 || colorTransfer == 7
}

func resolveCompatibleVideoSurfaceHdrRequired(_ state: CompatibleVideoSurfaceState) -> Bool {
    requiresHdrSurfaceOutput(currentQualityId: state.currentQualityId, colorTransfer: state.colorTransfer)
}

func updateCompatibleVideoSurfaceColorTransfer(_ state: inout CompatibleVideoSurfaceState, colorTransfer: Int) {
    state.colorTransfer = colorTransfer
}

func shouldUseTextureSurfaceForFlip(isHdrSurface: Bool) -> Bool { !isHdrSurface }