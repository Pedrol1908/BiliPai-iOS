import Foundation

/// 上游 anime4k/gl/Anime4KPipelineRenderer.kt 的 Swift 对照：Anime4K GL 渲染管线计划（程序句柄 9 个属性、已编译 pass 缓存、FBO 步骤链、CNN 输入/输出尺寸与首帧/错误回调语义）。
struct Anime4KProgramHandlesSpec: Equatable {
    var program: Int
    var positionAttr: Int
    var texCoordAttr: Int
    var texMatrixUniform: Int
    var flipUniform: Int
    var positionScaleUniform: Int
    var textureUniform: Int
    var extraUniform0: Int = -1
    var extraUniform1: Int = -1
}

struct Anime4KPreparedPlanSpec: Equatable {
    var preset: String
    var cnnInputWidth: Int
    var cnnInputHeight: Int
    var outputWidth: Int
    var outputHeight: Int
    var stepCount: Int
    var valid: Bool
}

func resolveAnime4KPreparedPlanSpec(preset: String, cnnInputWidth: Int, cnnInputHeight: Int, outputWidth: Int, outputHeight: Int, stepCount: Int) -> Anime4KPreparedPlanSpec {
    let valid = cnnInputWidth > 0 && cnnInputHeight > 0 && outputWidth > 0 && outputHeight > 0 && stepCount >= 0
    return Anime4KPreparedPlanSpec(preset: preset, cnnInputWidth: cnnInputWidth, cnnInputHeight: cnnInputHeight, outputWidth: outputWidth, outputHeight: outputHeight, stepCount: max(stepCount, 0), valid: valid)
}

func anime4KProgramCacheKeySpec(preset: String, inputWidth: Int, inputHeight: Int, outputWidth: Int, outputHeight: Int) -> String {
    "\(preset)|\(inputWidth)x\(inputHeight)|\(outputWidth)x\(outputHeight)"
}