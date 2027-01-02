import Foundation

/// 上游 settings/AiProviderSwitchboardComponents.kt 的 Swift 对照：AI 供应商切换面板（延迟四态、排序键映射与 3 个场景短标签）。
enum AiProviderLatencyStateSpec: Equatable {
    case idle
    case testing
    case success(latencyMs: Int64)
    case failed(message: String)
}

struct AiProviderLatencySortKeySpec: Equatable {
    var failed: Bool
    var successLatencyMs: Int64?
    var isUntested: Bool
}

func resolveAiProviderLatencySortKey(_ state: AiProviderLatencyStateSpec) -> AiProviderLatencySortKeySpec {
    switch state {
    case .success(let latency): return AiProviderLatencySortKeySpec(failed: false, successLatencyMs: latency, isUntested: false)
    case .failed: return AiProviderLatencySortKeySpec(failed: true, successLatencyMs: nil, isUntested: false)
    case .idle, .testing: return AiProviderLatencySortKeySpec(failed: false, successLatencyMs: nil, isUntested: true)
    }
}

func resolveAiSceneShortTag(_ sceneId: String) -> String? {
    switch sceneId {
    case "SETTINGS_ASSISTANT": return "设置助手"
    case "VIDEO_COMPANION": return "视频伴读"
    case "BPX_MANAGED_AI": return "托管摘要"
    default: return nil
    }
}