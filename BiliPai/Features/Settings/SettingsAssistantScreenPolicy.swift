import Foundation

/// 上游 settings/SettingsAssistantScreen.kt 的 Swift 对照：设置助手页（图标备用 Sparkles；动作入口仅在插件启用且容器不属于目标时展示，按钮最小 48dp；页面参数含设置 ViewModel、onBack、onNavigate、可选视频导航、privacyLocked 默认 false 与请求解锁回调；进入时同步隐私锁并消费挂起入口请求；新会话确认框在代数/配置/启用状态变化时重置；多个弹层开关：目录、模型切换、技能选择、推理强度、历史、个人上下文选择与预览、重生成目标轮次、预览图索引；配置目标为内置插件设置页；折叠屏展开动效支持检测；生成中点击新会话先确认，否则直接新建；复制回答与打开搜索结果导航）。
let SETTINGS_ASSISTANT_SCREEN_SPEC_TITLE = "BiliPai AI"
let SETTINGS_ASSISTANT_SCREEN_SPEC_ICON_BUTTON_MIN_SIZE_DP: Float = 48

enum SettingsAssistantScreenSpecSheet: String, CaseIterable {
    case catalog = "catalog"
    case modelSwitcher = "modelSwitcher"
    case skillPicker = "skillPicker"
    case reasoningPicker = "reasoningPicker"
    case history = "history"
    case personalContextPicker = "personalContextPicker"
    case personalContextPreview = "personalContextPreview"
}

struct SettingsAssistantScreenSpecParams: Equatable {
    let onNavigateToVideoAvailable: Bool
    var privacyLocked: Bool = false
    var hasRequestPrivacyUnlock: Bool = false
    var showCloseButton: Bool = false
}

func shouldShowSettingsAssistantScreenSpecAction(assistantEnabled: Bool, isInsideTargetContainer: Bool) -> Bool {
    assistantEnabled && !isInsideTargetContainer
}

func shouldCreateSettingsAssistantScreenSpecViewModel(assistantEnabled: Bool) -> Bool {
    assistantEnabled
}

func shouldConfirmSettingsAssistantScreenSpecNewChat(isGenerating: Bool, hasTurns: Bool) -> Bool {
    isGenerating && hasTurns
}

func shouldResetSettingsAssistantScreenSpecConfirmFlag(currentGeneration: Int, lastGeneration: Int, currentConfigured: Bool, lastConfigured: Bool, enabled: Bool) -> Bool {
    currentGeneration != lastGeneration || currentConfigured != lastConfigured || !enabled
}

func resolveSettingsAssistantScreenSpecConfigTarget(pluginId: String) -> String {
    "BuiltinPluginSettings:" + pluginId
}

func shouldConsumeSettingsAssistantScreenSpecPendingEntryRequest(assistantAvailable: Bool) -> Bool {
    assistantAvailable
}

func shouldEnableSettingsAssistantScreenSpecLockUpdate(assistantAvailable: Bool) -> Bool {
    assistantAvailable
}

func shouldShowSettingsAssistantScreenSpecNewChatButton(hasTurns: Bool) -> Bool {
    hasTurns
}

func shouldConfirmSettingsAssistantScreenSpecResetDialog(showResetDialog: Bool) -> Bool {
    showResetDialog
}

func resolveSettingsAssistantScreenSpecPreviewImageIndex(requested: Int?, imageCount: Int) -> Int? {
    guard let requested = requested, requested >= 0, requested < imageCount else { return nil }
    return requested
}

func resolveSettingsAssistantScreenSpecRegenerateTarget(requested: Int64?, turnCount: Int) -> Int64? {
    guard let requested = requested, requested >= 0 else { return nil }
    if turnCount > 0 && Int(requested) >= turnCount { return nil }
    return requested
}