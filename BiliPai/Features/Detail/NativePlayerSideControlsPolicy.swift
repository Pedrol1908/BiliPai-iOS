import Foundation

/// 上游 video/ui/overlay/NativePlayerSideControls.kt 的 Swift 对照：MD3/Miuix 非玻璃播放器侧边按钮（34dp、默认圆角 8dp/图标 20dp、半透明黑底、关闭按钮槽校色）。
struct NativePlayerSideButtonSpec: Equatable {
    var buttonSizeDp: Float = 34
    var touchBoundsHeightDp: Float = 34
    var cornerRadiusDp: Float = 8
    var iconSizeDp: Float = 20
    var backgroundColorHex: UInt32 = 0x45000000
    var contentColorHex: UInt32 = 0xFFFFFFFF
    var buttonSlotColorCorrectionEnabled: Bool = false
}

func resolveNativePlayerSideButtonSpec(cornerRadiusDp: Int = 8, iconSizeDp: Int = 20) -> NativePlayerSideButtonSpec {
    var spec = NativePlayerSideButtonSpec()
    spec.cornerRadiusDp = Float(max(cornerRadiusDp, 0))
    spec.iconSizeDp = Float(max(iconSizeDp, 0))
    return spec
}

func shouldDisablePlayerSideButtonSlotColorCorrection() -> Bool { true }