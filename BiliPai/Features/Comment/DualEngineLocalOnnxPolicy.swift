import Foundation

/// 上游 comment/dualengine/DualEngineLocalOnnx.kt 的 Swift 对照：本地 ONNX 打分（最大序列 192、分块批 24、空闲 60 秒卸载模型、模型文件 mtime 变化触发重载）。
let DUAL_ENGINE_DEFAULT_MAX_SEQ_LEN = 192
let DUAL_ENGINE_MAX_CHUNK_BATCH = 24
let DUAL_ENGINE_IDLE_UNLOAD_DELAY_MS: Int64 = 60000

struct DualEngineLocalOnnxSpec: Equatable {
    var modelDir: String
    var isReady: Bool
    var maxSeqLen: Int
    var maxChunkBatch: Int
    var needsTokenTypeIds: Bool
    var idleUnloadDelayMs: Int64 = DUAL_ENGINE_IDLE_UNLOAD_DELAY_MS
}

func shouldReloadDualEngineModel(loadedModelMtime: Int64, currentModelMtime: Int64, loadedVocabMtime: Int64, currentVocabMtime: Int64) -> Bool {
    loadedModelMtime != currentModelMtime || loadedVocabMtime != currentVocabMtime
}

func resolveDualEngineLocalOnnxSpec(modelDir: String?, modelLoaded: Bool, needsTokenTypeIds: Bool) -> DualEngineLocalOnnxSpec {
    let dir = modelDir?.trimmingCharacters(in: .whitespacesAndNewlines) ?? ""
    return DualEngineLocalOnnxSpec(modelDir: dir, isReady: modelLoaded && !dir.isEmpty, maxSeqLen: DUAL_ENGINE_DEFAULT_MAX_SEQ_LEN, maxChunkBatch: DUAL_ENGINE_MAX_CHUNK_BATCH, needsTokenTypeIds: needsTokenTypeIds)
}

func resolveDualEngineChunkCount(tokenCount: Int, maxSeqLen: Int = DUAL_ENGINE_DEFAULT_MAX_SEQ_LEN) -> Int {
    let seq = max(maxSeqLen, 1)
    return max((max(tokenCount, 0) + seq - 1) / seq, tokenCount > 0 ? 1 : 0)
}

func shouldUnloadDualEngineModelOnIdle(idleMs: Int64) -> Bool { idleMs >= DUAL_ENGINE_IDLE_UNLOAD_DELAY_MS }