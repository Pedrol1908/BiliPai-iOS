import Foundation

/// 上游 settings/SettingsAssistantPlugin.kt 的 Swift 对照：设置助手插件入口（启用查询、11 类助手错误与 5 类配置错误的消息键映射）。
let SETTINGS_ASSISTANT_PLUGIN_ID = "SETTINGS_ASSISTANT"

func settingsAssistantEnabledSpec(plugins: [(id: String, enabled: Bool)]) -> Bool? {
    plugins.first(where: { $0.id == SETTINGS_ASSISTANT_PLUGIN_ID })?.enabled
}

func assistantErrorMessageKeySpec(kind: String) -> String {
    switch kind {
    case "AUTH": return "settings_ai_assistant_auth_error"
    case "RATE_LIMIT": return "settings_ai_assistant_limit_error"
    case "NOT_FOUND": return "settings_ai_assistant_not_found_error"
    case "BAD_REQUEST": return "settings_ai_assistant_bad_request_error"
    case "SERVER": return "settings_ai_assistant_server_error"
    case "REDIRECT": return "settings_ai_assistant_redirect_error"
    case "TIMEOUT": return "settings_ai_assistant_timeout_error"
    case "EMPTY_ANSWER": return "settings_ai_assistant_empty_answer_error"
    default: return "settings_ai_assistant_ask_error"
    }
}

func assistantConfigErrorMessageKeySpec(kind: String) -> String {
    switch kind {
    case "INVALID_URL": return "settings_ai_assistant_url_error"
    case "INSECURE_PUBLIC_HTTP": return "settings_ai_assistant_https_required_error"
    case "EMPTY_MODEL": return "settings_ai_assistant_model_required_error"
    case "EMPTY_KEY": return "settings_ai_assistant_key_required_error"
    case "KEYSTORE_FAILED": return "settings_ai_assistant_keystore_error"
    default: return "settings_ai_assistant_ask_error"
    }
}