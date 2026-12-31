import Foundation
import Combine

/// AI 模型配置（OpenAI 兼容 chat/completions 接口；apiKey 仅保存在本机）
final class AIChatSettings: ObservableObject {
    static let shared = AIChatSettings()
    @Published var baseURL: String { didSet { UserDefaults.standard.set(baseURL, forKey: "bilipai.ai.baseURL") } }
    @Published var apiKey: String { didSet { UserDefaults.standard.set(apiKey, forKey: "bilipai.ai.apiKey") } }
    @Published var model: String { didSet { UserDefaults.standard.set(model, forKey: "bilipai.ai.model") } }
    @Published var systemPrompt: String { didSet { UserDefaults.standard.set(systemPrompt, forKey: "bilipai.ai.systemPrompt") } }

    private init() {
        let u = UserDefaults.standard
        baseURL = u.string(forKey: "bilipai.ai.baseURL") ?? "https://api.openai.com/v1"
        apiKey = u.string(forKey: "bilipai.ai.apiKey") ?? ""
        model = u.string(forKey: "bilipai.ai.model") ?? "gpt-4o-mini"
        systemPrompt = u.string(forKey: "bilipai.ai.systemPrompt") ?? "你是 BiliPai 内置 AI 助手，请用简洁中文回答。"
    }

    /// 导出 AI 模型配置 JSON（可选择是否包含 API Key）
    func exportJSON(includeAPIKey: Bool) -> String {
        var payload: [String: String] = [
            "baseURL": baseURL,
            "model": model,
            "systemPrompt": systemPrompt
        ]
        if includeAPIKey { payload["apiKey"] = apiKey }
        if let data = try? JSONSerialization.data(withJSONObject: payload, options: [.prettyPrinted, .sortedKeys]),
           let text = String(data: data, encoding: .utf8) { return text }
        return "{}"
    }

    /// 从 JSON 文本导入配置，成功返回 nil，失败返回错误提示
    func importJSON(_ text: String) -> String? {
        let trimmed = text.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmed.isEmpty else { return "剪贴板为空" }
        guard let data = trimmed.data(using: .utf8),
              let object = try? JSONSerialization.jsonObject(with: data) as? [String: Any] else {
            return "无法解析 AI 配置 JSON"
        }
        func string(_ keys: [String]) -> String? {
            for key in keys {
                if let value = object[key] as? String { return value }
            }
            return nil
        }
        let base = string(["baseURL", "baseUrl", "base_url", "endpoint", "url"])
        let modelName = string(["model", "modelName", "model_name"])
        let prompt = string(["systemPrompt", "system_prompt"])
        let key = string(["apiKey", "api_key", "key"])
        guard base != nil || modelName != nil || prompt != nil || key != nil else {
            return "未找到可识别的 AI 配置字段"
        }
        if let base { baseURL = base.trimmingCharacters(in: .whitespacesAndNewlines) }
        if let modelName { model = modelName.trimmingCharacters(in: .whitespacesAndNewlines) }
        if let prompt { systemPrompt = prompt }
        if let key, !key.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty {
            apiKey = key.trimmingCharacters(in: .whitespacesAndNewlines)
        }
        return nil
    }
}
