import Foundation

/// 上游 comment/dualengine/DualEngineRuntime.kt 的 Swift 对照：双引擎运行时安装契约（模型目录、批量评分闭包注入与就绪检查）。
let DUAL_ENGINE_MODEL_DIR_NAME = "dual_engine_models"

struct DualEngineRuntimeInstallResult: Equatable {
    var modelDirectoryPath: String
    var scorerInstalled: Bool
    var readyCheckerInstalled: Bool
    var localOnnxAttached: Bool
}

func resolveDualEngineModelDir(filesDirectory: URL) -> URL {
    filesDirectory.appendingPathComponent(DUAL_ENGINE_MODEL_DIR_NAME, isDirectory: true)
}

func resolveDualEngineModelDirPath(filesDirectoryPath: String) -> String {
    let base = filesDirectoryPath.trimmingCharacters(in: CharacterSet(charactersIn: "/"))
    return "/" + base + "/" + DUAL_ENGINE_MODEL_DIR_NAME
}

/// 运行时就绪 = 模型包完整且 ORT 动态库存在。
func isDualEngineRuntimeReady(modelPackReady: Bool, ortRuntimeAvailable: Bool) -> Bool {
    modelPackReady && ortRuntimeAvailable
}

func resolveDualEngineInstallResult(modelDirectoryPath: String) -> DualEngineRuntimeInstallResult {
    DualEngineRuntimeInstallResult(modelDirectoryPath: modelDirectoryPath, scorerInstalled: true, readyCheckerInstalled: true, localOnnxAttached: true)
}