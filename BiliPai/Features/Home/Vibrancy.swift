import Foundation

/// 上游 liquid/Vibrancy.kt 的 Swift 对照：玻璃背景饱和度控制（钳制到 0...2，亮度 0/对比度 1）。
func resolveVibrancySaturation(_ saturation: Float = 1.5) -> Float {
    min(max(saturation, 0), 2)
}

struct VibrancyColorControls: Equatable {
    let brightness: Float = 0
    let contrast: Float = 1
    let saturation: Float
}

func resolveVibrancyColorControls(saturation: Float = 1.5) -> VibrancyColorControls {
    VibrancyColorControls(saturation: resolveVibrancySaturation(saturation))
}