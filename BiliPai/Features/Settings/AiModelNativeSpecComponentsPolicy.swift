import Foundation

/// 上游 settings/AiModelNativeSpecComponents.kt 的 Swift 对照：AI 模型原生规格组件（模型名/量化/上下文窗口/能力标签、下载进度与端点能力缓存）。
struct AiModelNativeSpecComponentsSpec: Equatable {
    var modelName: String
    var quantization: String?
    var contextWindowTokens: Int
    var capacityTag: String?
    var downloadProgress: Float
    var isDownloading: Bool
    var endpointCapabilityCached: Bool
    var canSelect: Bool
}

func resolveAiModelNativeSpecComponentsSpec(modelName: String, quantization: String?, contextWindowTokens: Int, downloadedBytes: Int64, totalBytes: Int64, isDownloading: Bool, endpointCapabilityCached: Bool) -> AiModelNativeSpecComponentsSpec {
    let progress: Float
    if totalBytes > 0 { progress = Float(min(max(Double(downloadedBytes) / Double(totalBytes), 0), 1)) } else { progress = 0 }
    let tag: String? = contextWindowTokens >= 8192 ? "长上下文" : nil
    return AiModelNativeSpecComponentsSpec(modelName: modelName, quantization: quantization, contextWindowTokens: max(contextWindowTokens, 0), capacityTag: tag, downloadProgress: progress, isDownloading: isDownloading, endpointCapabilityCached: endpointCapabilityCached, canSelect: !modelName.isEmpty && !isDownloading)
}

func resolveAiModelDownloadPercentLabel(_ spec: AiModelNativeSpecComponentsSpec) -> String {
    String(format: "%d%%", Int((spec.downloadProgress * 100).rounded()))
}