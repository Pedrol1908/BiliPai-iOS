import Foundation

/// 上游 anime4k/gl/Fsr1Shaders.kt 的 Swift 对照：AMD FSR 1.0 GLES 3.0 RGB 着色器（EASU 12-tap / RCAS 5-tap、无自定义卷积核、片元精度与采样路径常量）。
struct Fsr1ShadersPolicySpec: Equatable {
    var usesEasu12Tap: Bool = true
    var usesRcas5Tap: Bool = true
    var customConvolutionKernel: Bool = false
    var usesGles3RGBFragShader: Bool = true
    var rcasSharpness: Float
    var passCount: Int = 2
}

func resolveFsr1ShadersPolicySpec(sharpness: Float) -> Fsr1ShadersPolicySpec {
    Fsr1ShadersPolicySpec(rcasSharpness: min(max(sharpness, 0), 1))
}

func resolveFsr1PassOrder() -> [String] { ["EASU", "RCAS"] }
func shouldUsePlainGlslSamplingForFsr1() -> Bool { true }