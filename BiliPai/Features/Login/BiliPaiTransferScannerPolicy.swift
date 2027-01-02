import Foundation

/// 上游 login/BiliPaiTransferScanner.kt 的 Swift 对照：扫码器相机选择（后摄优先、否则前摄、都无则不可用）与 EXIF 方向角度映射。
func resolvePreferredScannerCameraSelector(hasBackCamera: Bool, hasFrontCamera: Bool) -> String? {
    if hasBackCamera { return "BACK" }
    if hasFrontCamera { return "FRONT" }
    return nil
}

func scannerExifOrientationDegrees(_ orientation: Int) -> Int {
    switch orientation {
    case 3: return 180
    case 6: return 90
    case 8: return 270
    default: return 0
    }
}

struct BiliPaiTransferScannerSpec: Equatable {
    var cameraSelector: String?
    var canScan: Bool
    var showsViewfinder: Bool
}

func resolveBiliPaiTransferScannerSpec(hasBackCamera: Bool, hasFrontCamera: Bool, permissionGranted: Bool) -> BiliPaiTransferScannerSpec {
    let selector = resolvePreferredScannerCameraSelector(hasBackCamera: hasBackCamera, hasFrontCamera: hasFrontCamera)
    return BiliPaiTransferScannerSpec(cameraSelector: selector, canScan: permissionGranted && selector != nil, showsViewfinder: permissionGranted && selector != nil)
}