import Foundation

/// 上游 login/LoginComponents.kt 的 Swift 对照：登录页调色板派生（深/浅强调遮罩 0.28/0.16、描边 0.18/0.34、禁用 0.42、叠加 0.46/0.58、三色光球透明度与三级文字 0.74 等 37 色结构与派生规则）。
struct LoginPaletteMetricsSpec: Equatable {
    var accentScrimAlpha: Float
    var subtleStrokeAlpha: Float
    var disabledAlpha: Float = 0.42
    var overlayAlpha: Float
    var orbBlueAlpha: Float
    var orbPurpleAlpha: Float
    var orbMintAlpha: Float
    var tertiaryTextAlpha: Float = 0.74
    var lightBottomContainerAlpha: Float = 0.34
}

func resolveLoginPaletteMetricsSpec(darkTheme: Bool) -> LoginPaletteMetricsSpec {
    LoginPaletteMetricsSpec(accentScrimAlpha: darkTheme ? 0.28 : 0.16, subtleStrokeAlpha: darkTheme ? 0.18 : 0.34, overlayAlpha: darkTheme ? 0.46 : 0.58, orbBlueAlpha: darkTheme ? 0.34 : 0.28, orbPurpleAlpha: darkTheme ? 0.28 : 0.24, orbMintAlpha: darkTheme ? 0.24 : 0.22)
}