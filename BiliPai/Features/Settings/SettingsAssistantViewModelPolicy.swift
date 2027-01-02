import Foundation

/// 上游 settings/SettingsAssistantViewModel.kt 的 Swift 对照：设置助手 ViewModel 策略（AssistantPlanFeedback 默认 messageRes=0、rawMessage=nil、isError=false、canUndo=false；变更计划与个人整理计划挂起对话框含 turnId 与 confirmationId；发送预览含配置/问题/搜索结果/上下文条目/历史/基础轮次/清空草稿/插件摘要/设置状态快照；UiState 含模型配置、配置槽位、按提供者与配置档案缓存的可选模型、拉取与切换状态、草稿、会话、轮次、技能、置顶技能、附件图片与附加中标志、隐私锁定、个人上下文与加载/错误、临时会话、公开收藏夹与加载状态、账号身份代数、插件代数、密钥清除纪元、挂起对话框、撤销计划与撤销组织项、计划忙碌、反馈与内联警告；generating 判定为最后轮次状态 GENERATING；pinnedSkill 仅在技能存在且启用时生效；插件被禁用时重置；插件代数变化时以新代数重置）。
struct SettingsAssistantViewModelSpecPlanFeedback: Equatable {
    var messageRes: Int = 0
    var rawMessage: String? = nil
    var isError: Bool = false
    var canUndo: Bool = false
}

struct SettingsAssistantViewModelSpecPendingChangeDialog: Equatable {
    let turnId: Int64?
    let planId: String
    let confirmationId: String
}

struct SettingsAssistantViewModelSpecPendingOrganizationDialog: Equatable {
    let turnId: Int64?
    let planId: String
    let confirmationId: String
}

struct SettingsAssistantViewModelSpecSendPreview: Equatable {
    let question: String
    let resultCount: Int
    let entryCount: Int
    let historyCount: Int
    let baseTurnCount: Int
    let clearDraft: Bool
    let pluginSummary: String
    let hasSettingsSnapshot: Bool
}

struct SettingsAssistantViewModelSpecUiState: Equatable {
    var configured: Bool = false
    var draft: String = ""
    var isGenerating: Bool = false
    var pinnedSkillId: String? = nil
    var pinnedSkillEnabled: Bool = false
    var attachedImageCount: Int = 0
    var isAttachingImage: Bool = false
    var privacyLocked: Bool = false
    var loadingPersonalContext: Bool = false
    var personalContextError: String? = nil
    var ephemeralSession: Bool = false
    var loadingFavoriteFolders: Bool = false
    var accountGeneration: Int = 0
    var pluginGeneration: Int = 0
    var keyClearEpoch: Int = 0
    var planBusy: Bool = false
    var inlineWarning: String? = nil
}

func resolveSettingsAssistantViewModelSpecGenerating(lastTurnStatus: String?) -> Bool {
    lastTurnStatus == "GENERATING"
}

func resolveSettingsAssistantViewModelSpecPinnedSkill(pinnedSkillId: String?, skills: [(id: String, enabled: Bool)]) -> (id: String, enabled: Bool)? {
    guard let pinnedSkillId = pinnedSkillId else { return nil }
    return skills.first { $0.id == pinnedSkillId && $0.enabled }
}

func shouldResetSettingsAssistantViewModelSpecOnPlugin(pluginEnabled: Bool) -> Bool {
    !pluginEnabled
}

func shouldResetSettingsAssistantViewModelSpecOnPluginGeneration(currentGeneration: Int, nextGeneration: Int) -> Bool {
    currentGeneration != nextGeneration
}

func resolveSettingsAssistantViewModelSpecConfirmationId(prefix: String, turnId: Int64?) -> String {
    let suffix = turnId.map { String($0) } ?? "pending"
    return prefix + ":" + suffix
}

func shouldEnableSettingsAssistantViewModelSpecUndo(feedback: SettingsAssistantViewModelSpecPlanFeedback, hasPlan: Bool) -> Bool {
    feedback.canUndo && hasPlan && !feedback.isError
}

func shouldLockSettingsAssistantViewModelSpecPrivacy(privacyLocked: Bool, ephemeralSession: Bool) -> Bool {
    privacyLocked || ephemeralSession
}