import Foundation

/// 上游 settings/SettingsAssistantToolPolicy.kt 的 Swift 对照：设置助手受控原生工具（12 个工具内部 id/adapter 名、最多 4 个提案计划、单档案 16 处变更与执行结果结构）。
let SETTINGS_QUERY_TOOL_INTERNAL_ID = "settings.query"
let SETTINGS_QUERY_TOOL_ADAPTER_NAME = "settings_query"
let SETTINGS_INSPECT_TOOL_INTERNAL_ID = "settings.inspect"
let SETTINGS_INSPECT_TOOL_ADAPTER_NAME = "settings_inspect"
let SETTINGS_LIST_WRITABLE_TOOL_INTERNAL_ID = "settings.list_writable"
let SETTINGS_LIST_WRITABLE_TOOL_ADAPTER_NAME = "settings_list_writable"
let SETTINGS_PROPOSE_CHANGE_TOOL_INTERNAL_ID = "settings.propose_change"
let SETTINGS_PROPOSE_CHANGE_TOOL_ADAPTER_NAME = "settings_propose_change"
let SETTINGS_PROPOSE_PROFILES_TOOL_INTERNAL_ID = "settings.propose_profiles"
let SETTINGS_PROPOSE_PROFILES_TOOL_ADAPTER_NAME = "settings_propose_profiles"
let SKILL_LOAD_TOOL_INTERNAL_ID = "skill.load"
let SKILL_LOAD_TOOL_ADAPTER_NAME = "skill_load"
let UI_RENDER_WIDGET_TOOL_INTERNAL_ID = "ui.render_widget"
let UI_RENDER_WIDGET_TOOL_ADAPTER_NAME = "ui_render_widget"
let PERSONAL_REQUEST_CONTEXT_TOOL_INTERNAL_ID = "personal.request_context"
let PERSONAL_REQUEST_CONTEXT_TOOL_ADAPTER_NAME = "personal_request_context"
let PERSONAL_PROPOSE_ORG_TOOL_INTERNAL_ID = "personal.propose_organization"
let PERSONAL_PROPOSE_ORG_TOOL_ADAPTER_NAME = "personal_propose_organization"
let PUBLIC_BANGUMI_TODAY_TOOL_INTERNAL_ID = "bangumi.query_today"
let PUBLIC_BANGUMI_TODAY_TOOL_ADAPTER_NAME = "bangumi_query_today"
let MAX_ASSISTANT_PROPOSED_PLANS = 4
let MAX_CHANGES_PER_PROPOSED_PROFILE = 16

let ASSISTANT_TOOL_ADAPTER_MAP: [String: String] = [
    SETTINGS_QUERY_TOOL_INTERNAL_ID: SETTINGS_QUERY_TOOL_ADAPTER_NAME,
    SETTINGS_INSPECT_TOOL_INTERNAL_ID: SETTINGS_INSPECT_TOOL_ADAPTER_NAME,
    SETTINGS_LIST_WRITABLE_TOOL_INTERNAL_ID: SETTINGS_LIST_WRITABLE_TOOL_ADAPTER_NAME,
    SETTINGS_PROPOSE_CHANGE_TOOL_INTERNAL_ID: SETTINGS_PROPOSE_CHANGE_TOOL_ADAPTER_NAME,
    SETTINGS_PROPOSE_PROFILES_TOOL_INTERNAL_ID: SETTINGS_PROPOSE_PROFILES_TOOL_ADAPTER_NAME,
    SKILL_LOAD_TOOL_INTERNAL_ID: SKILL_LOAD_TOOL_ADAPTER_NAME,
    UI_RENDER_WIDGET_TOOL_INTERNAL_ID: UI_RENDER_WIDGET_TOOL_ADAPTER_NAME,
    PERSONAL_REQUEST_CONTEXT_TOOL_INTERNAL_ID: PERSONAL_REQUEST_CONTEXT_TOOL_ADAPTER_NAME,
    PERSONAL_PROPOSE_ORG_TOOL_INTERNAL_ID: PERSONAL_PROPOSE_ORG_TOOL_ADAPTER_NAME,
    PUBLIC_BANGUMI_TODAY_TOOL_INTERNAL_ID: PUBLIC_BANGUMI_TODAY_TOOL_ADAPTER_NAME,
]

func isKnownAssistantToolInternalIdSpec(_ id: String) -> Bool { ASSISTANT_TOOL_ADAPTER_MAP[id] != nil }

func resolveAssistantToolAdapterNameSpec(internalId: String) -> String? { ASSISTANT_TOOL_ADAPTER_MAP[internalId] }

struct SettingsToolExecutionOutcomeSpec: Equatable {
    var callId: String
    var adapterName: String
    var executed: Bool
    var contentForModel: String
    var proposedProfileName: String
    var proposedPlanCount: Int
    var hasPersonalContextRequest: Bool
    var hasLiveWidget: Bool
    var loadedSkillName: String?
    var activitySummary: String
}