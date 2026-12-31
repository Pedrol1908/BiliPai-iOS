import Foundation

/// 上游 InteractiveVideoChoicePolicy.kt 的 Swift 对照：互动视频问题触发/轮询间隔/自动选择/倒计时与跳转动作解析。
struct InteractiveChoiceUiModel: Equatable {
    let edgeId: Int64
    let cid: Int64
    let text: String
    var isDefault: Bool = false
    var nativeAction: String = ""
    var x: Int? = nil
    var y: Int? = nil
    var textAlign: Int = 0
}

struct InteractiveChoicePanelUiState: Equatable {
    var visible: Bool = false
    var title: String = "剧情分支"
    var edgeId: Int64 = 0
    var questionId: Int64 = 0
    var questionType: Int = 1
    var choices: [InteractiveChoiceUiModel] = []
    var remainingMs: Int64? = nil
    var pauseVideo: Bool = false
    var sourceVideoWidth: Int = 0
    var sourceVideoHeight: Int = 0
}

enum InteractiveVideoChoicePolicy {
    static func shouldTriggerInteractiveQuestion(currentPositionMs: Int64, triggerTimeMs: Int64) -> Bool {
        currentPositionMs >= triggerTimeMs
    }

    static func resolveInteractiveQuestionPollingIntervalMs(currentPositionMs: Int64, triggerTimeMs: Int64, isPlaying: Bool) -> Int64 {
        if !isPlaying { return 1000 }
        let remainingMs = max(triggerTimeMs - currentPositionMs, 0)
        if remainingMs <= 1000 { return 100 }
        if remainingMs <= 5000 { return 250 }
        if remainingMs <= 15000 { return 500 }
        return 1000
    }

    static func resolveInteractiveAutoChoice(choices: [InteractiveChoiceUiModel]) -> InteractiveChoiceUiModel? {
        if choices.isEmpty { return nil }
        return choices.first(where: { $0.isDefault }) ?? choices.first
    }

    static func normalizeInteractiveCountdownMs(rawDurationMs: Int) -> Int64? {
        rawDurationMs > 0 ? Int64(rawDurationMs) : nil
    }

    static func resolveInteractiveCountdownUpdateIntervalMs(remainingMs: Int64) -> Int64 {
        let safe = max(remainingMs, 0)
        if safe <= 1000 { return 100 }
        if safe <= 3000 { return 150 }
        if safe <= 10000 { return 250 }
        return 500
    }

    static func resolveInteractiveQuestionTriggerMs(edgeStartPositionMs: Int64, triggerOffsetMs: Int64) -> Int64 {
        max(edgeStartPositionMs + triggerOffsetMs, 0)
    }

    static func resolveInteractiveQuestionTriggerMsOrNull(edgeStartPositionMs: Int64, startTimeR: Int) -> Int64? {
        if startTimeR < 0 { return nil }
        return resolveInteractiveQuestionTriggerMs(edgeStartPositionMs: edgeStartPositionMs, triggerOffsetMs: Int64(startTimeR))
    }

    static func resolveInteractiveChoiceCid(choiceCid: Int64, platformAction: String, currentCid: Int64) -> Int64? {
        let action = parseInteractiveJumpAction(platformAction)
        let cidFromAction = action?.cid ?? 0
        if choiceCid > 0 { return choiceCid }
        if cidFromAction > 0 { return cidFromAction }
        if currentCid > 0 { return currentCid }
        return nil
    }

    static func resolveInteractiveChoiceEdgeId(choiceEdgeId: Int64, platformAction: String) -> Int64? {
        if choiceEdgeId > 0 { return choiceEdgeId }
        guard let edgeId = parseInteractiveJumpAction(platformAction)?.edgeId, edgeId > 0 else { return nil }
        return edgeId
    }

    private struct InteractiveJumpAction {
        let edgeId: Int64
        let cid: Int64
    }

    private static func parseInteractiveJumpAction(_ platformAction: String) -> InteractiveJumpAction? {
        if platformAction.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty { return nil }
        let tokens = platformAction.trimmingCharacters(in: .whitespacesAndNewlines).split(whereSeparator: { $0.isWhitespace }).map(String.init).filter { !$0.isEmpty }
        if tokens.count < 3 { return nil }
        if tokens[0].lowercased() != "jump" { return nil }
        guard let edgeId = Int64(tokens[1]), let cid = Int64(tokens[2]) else { return nil }
        return InteractiveJumpAction(edgeId: edgeId, cid: cid)
    }
}