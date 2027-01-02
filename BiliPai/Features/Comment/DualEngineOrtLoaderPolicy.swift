import Foundation

/// 上游 comment/dualengine/DualEngineOrtLoader.kt 的 Swift 对照：双引擎 ONNX Runtime 本地加载（不在 APK 打包；runtime 目录下两个 .so 需存在且 >1KB；互斥加载与失败不崩溃）。
let DUAL_ENGINE_ORT_MIN_LIBRARY_BYTES: Int64 = 1024
let DUAL_ENGINE_ORT_RUNTIME_DIR_NAME = "runtime"
let DUAL_ENGINE_ORT_LIBRARIES = ["libonnxruntime.so", "libonnxruntime4j_jni.so"]

struct DualEngineOrtRuntimeSpec: Equatable {
    var runtimeDir: String
    var requiredLibraries: [String]
    var requiresAllLibrariesAboveMinSize: Bool = true
    var serializesLoad: Bool = true
    var packagesNativeLibrariesInApk: Bool = false
}

func resolveDualEngineOrtRuntimeDir(modelDir: String) -> String {
    (modelDir as NSString).appendingPathComponent(DUAL_ENGINE_ORT_RUNTIME_DIR_NAME)
}

func hasDualEngineOrtRuntime(modelDir: String?, librarySizes: [String: Int64]) -> Bool {
    guard let modelDir = modelDir, !modelDir.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty else { return false }
    return DUAL_ENGINE_ORT_LIBRARIES.allSatisfy { (librarySizes[$0] ?? 0) > DUAL_ENGINE_ORT_MIN_LIBRARY_BYTES }
}

func resolveDualEngineOrtRuntimeSpec(modelDir: String) -> DualEngineOrtRuntimeSpec {
    DualEngineOrtRuntimeSpec(runtimeDir: resolveDualEngineOrtRuntimeDir(modelDir: modelDir), requiredLibraries: DUAL_ENGINE_ORT_LIBRARIES)
}

func shouldFailQuietlyWhenDualEngineRuntimeMissing() -> Bool { true }