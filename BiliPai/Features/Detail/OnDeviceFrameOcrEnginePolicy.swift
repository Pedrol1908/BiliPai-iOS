import Foundation

/// 上游 video/ocr/OnDeviceFrameOcrEngine.kt 的 Swift 对照：端侧画面 OCR 错误文案归一化、识别块清洗与取消透传约定（不上传截图、不依赖外部 API Key）。
enum VideoFrameOcrResultPolicy: Equatable {
    case success([String])
    case failure(String)
}

func resolveOcrFailureMessage(_ rawMessage: String?) -> String {
    let trimmed = rawMessage?.trimmingCharacters(in: .whitespacesAndNewlines) ?? ""
    return trimmed.isEmpty ? "文字识别失败，请重试" : trimmed
}

func normalizeOcrBlocks(_ blocks: [String]) -> [String] {
    var seen = Set<String>()
    var result: [String] = []
    for block in blocks {
        let trimmed = block.trimmingCharacters(in: .whitespacesAndNewlines)
        if !trimmed.isEmpty && seen.insert(trimmed).inserted { result.append(trimmed) }
    }
    return result
}

func resolveOcrResult(blocks: [String]) -> VideoFrameOcrResultPolicy {
    .success(normalizeOcrBlocks(blocks))
}

func shouldPropagateOcrCancellation() -> Bool { true }
func shouldUploadOcrImageToNetwork() -> Bool { false }