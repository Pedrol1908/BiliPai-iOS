import Foundation

/// 上游 UltraHdrPreviewPolicy.kt 的 Swift 对照：Ultra HDR 预览弹窗颜色模式与 Gainmap 门槛。
enum UltraHdrPreviewPolicy {
    static let colorModeDefault = 0
    static let colorModeHdr = 2
    static let androidUpsideDownCakeSdk = 34

    static func resolveUltraHdrWindowColorMode(hasGainmap: Bool, boostEnabled: Bool, isDismissing: Bool, sdkInt: Int = 34) -> Int {
        if sdkInt >= androidUpsideDownCakeSdk && hasGainmap && boostEnabled && !isDismissing { return colorModeHdr }
        return colorModeDefault
    }

    static func bitmapHasUltraHdrGainmap(hasGainmap: Bool, sdkInt: Int = 34) -> Bool {
        sdkInt >= androidUpsideDownCakeSdk && hasGainmap
    }
}