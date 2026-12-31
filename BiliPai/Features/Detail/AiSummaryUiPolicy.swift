import Foundation

/// 上游 AiSummaryUiPolicy.kt 的 Swift 对照：AI 总结加载中/排队/登录/无语音/失败等提示状态与文案。
enum AiSummaryPromptTone: Equatable { case info, muted, warning }

struct AiSummaryPromptState: Equatable {
    let title: String
    let message: String
    let tone: AiSummaryPromptTone
    var actionLabel: String? = nil
}

struct AiSummaryFetchDiagnosis: Equatable {
    var status: AiSummaryFetchStatus = .other
}

enum AiSummaryUiPolicy {
    static func initialAiSummaryPromptState() -> AiSummaryPromptState {
        AiSummaryPromptState(title: "AI 总结加载中", message: "正在获取这条视频的 AI 总结，请稍等一下。", tone: .info)
    }

    static func queuedAiSummaryPendingPromptState() -> AiSummaryPromptState {
        AiSummaryPromptState(title: "AI 总结暂未生成完成", message: "这条视频还在后台排队，稍后下拉刷新或重新进入页面再试。", tone: .muted, actionLabel: "重新获取")
    }

    static func resolveAiSummaryPromptState(diagnosis: AiSummaryFetchDiagnosis) -> AiSummaryPromptState? {
        switch diagnosis.status {
        case .available: return nil
        case .queued: return AiSummaryPromptState(title: "AI 总结生成中", message: "这条视频还在排队生成总结，稍后会自动再试一次。", tone: .info)
        case .unauthorized: return AiSummaryPromptState(title: "登录后可查看 AI 总结", message: "当前桌面接口需要登录态，登录后再打开视频详情试试。", tone: .muted)
        case .noSpeech: return AiSummaryPromptState(title: "暂未识别到可总结语音", message: "这条视频可能语音较少，当前没有生成 AI 总结。", tone: .muted)
        case .noSummary: return AiSummaryPromptState(title: "当前没有 AI 总结", message: "这条视频暂时没有可展示的 AI 总结内容。", tone: .muted)
        case .unsupported: return AiSummaryPromptState(title: "当前视频暂不支持 AI 总结", message: "桌面端接口返回该视频暂不支持 AI 总结。", tone: .muted)
        case .retryableFailure: return AiSummaryPromptState(title: "AI 总结加载失败", message: "这次请求被风控或网络打断了，稍后重进页面通常可以恢复。", tone: .warning, actionLabel: "重试")
        case .apiError, .failure, .other: return AiSummaryPromptState(title: "AI 总结暂时不可用", message: "接口这次没有成功返回结果，可以稍后再试或导出日志反馈。", tone: .warning, actionLabel: "重试")
        }
    }
}