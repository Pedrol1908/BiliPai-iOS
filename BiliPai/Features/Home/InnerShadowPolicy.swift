import Foundation

/// 上游 home/components/liquid/InnerShadow.kt 的 Swift 对照：内阴影默认参数与安全换算（半径/透明度钳制，空阴影回退透明零偏移）。
struct InnerShadowSpec: Equatable {
    var radiusDp: Float = 24
    var offsetXDp: Float = 0
    var offsetYDp: Float = 24
    var colorHex: UInt32 = 0x000000
    var colorAlpha: Float = 0.15
    var alpha: Float = 1
    var blendMode: String = "SrcOver"
}

func resolveInnerShadowSpecDefaults() -> InnerShadowSpec { InnerShadowSpec() }

/// 将材质参数转成绘制参数：半径不小于 0，alpha 限制在 0...1，缺失时透明/零。
func resolveInnerShadowDrawParams(_ shadow: InnerShadowSpec?) -> (radiusPx: Float, offsetX: Float, offsetY: Float, colorAlpha: Float, alpha: Float, blendMode: String) {
    guard let shadow = shadow else { return (0, 0, 0, 0, 0, "SrcOver") }
    return (max(shadow.radiusDp, 0), shadow.offsetXDp, shadow.offsetYDp, min(max(shadow.colorAlpha, 0), 1), min(max(shadow.alpha, 0), 1), shadow.blendMode)
}

func defaultInnerShadowAlpha() -> Float { 1 }