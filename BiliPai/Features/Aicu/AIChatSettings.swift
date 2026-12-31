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
}
