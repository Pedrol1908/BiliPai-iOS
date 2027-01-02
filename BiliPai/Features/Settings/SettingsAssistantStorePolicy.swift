import Foundation

/// 上游 settings/SettingsAssistantStore.kt 的 Swift 对照：设置助手工具预算（最多 5 轮工具、24 步上限与达到上限后的中文收尾提示文案）。
let SETTINGS_ASSISTANT_MAX_TOOL_ROUNDS = 5
let SETTINGS_ASSISTANT_MAX_TOOL_STEPS = 24
let SETTINGS_ASSISTANT_TOOL_WRAP_UP_NUDGE = "【系统提示】本轮工具调用次数已达上限，请停止调用任何工具，直接基于以上已查到的结果用自然语言给用户清晰、完整的最终回答（禁止输出任何 DSML 或工具调用标签）。"

struct AssistantToolBudgetSpec: Equatable {
    var usedRounds: Int
    var usedSteps: Int
    var maxRounds: Int = SETTINGS_ASSISTANT_MAX_TOOL_ROUNDS
    var maxSteps: Int = SETTINGS_ASSISTANT_MAX_TOOL_STEPS
    var exhausted: Bool
    var wrapUpNudge: String?
}

func resolveAssistantToolBudgetSpec(usedRounds: Int, usedSteps: Int) -> AssistantToolBudgetSpec {
    let rounds = max(usedRounds, 0)
    let steps = max(usedSteps, 0)
    let exhausted = rounds >= SETTINGS_ASSISTANT_MAX_TOOL_ROUNDS || steps >= SETTINGS_ASSISTANT_MAX_TOOL_STEPS
    return AssistantToolBudgetSpec(usedRounds: rounds, usedSteps: steps, exhausted: exhausted, wrapUpNudge: exhausted ? SETTINGS_ASSISTANT_TOOL_WRAP_UP_NUDGE : nil)
}

func remainingAssistantToolStepsSpec(usedSteps: Int) -> Int { max(SETTINGS_ASSISTANT_MAX_TOOL_STEPS - max(usedSteps, 0), 0) }