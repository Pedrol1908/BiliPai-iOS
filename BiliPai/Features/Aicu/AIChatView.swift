import Foundation
import SwiftUI
import UIKit

struct AIChatMessage: Identifiable, Equatable, Codable {
    let id: UUID
    let role: String
    var content: String

    init(id: UUID = UUID(), role: String, content: String) {
        self.id = id
        self.role = role
        self.content = content
    }
}

enum AIChatError: LocalizedError {
    case invalidURL
    case invalidResponse
    case http(Int, String)

    var errorDescription: String? {
        switch self {
        case .invalidURL: return "AI 接口地址无效"
        case .invalidResponse: return "AI 返回格式无法解析"
        case .http(let code, let body): return body.isEmpty ? "AI 请求失败（HTTP \(code)）" : "AI 请求失败（HTTP \(code)）：\(body)"
        }
    }
}

@MainActor
final class AIChatModel: ObservableObject {
    @Published private(set) var messages: [AIChatMessage] = []
    @Published var input = ""
    @Published private(set) var sending = false
    @Published var errorMessage: String?
    private let settings = AIChatSettings.shared
    private let historyKey = "bilipai.ai.history.v1"

    init() {
        if let data = UserDefaults.standard.data(forKey: historyKey),
           let saved = try? JSONDecoder().decode([AIChatMessage].self, from: data) {
            messages = saved
        }
    }

    private func persist() {
        let trimmed = messages.count > 100 ? Array(messages.suffix(100)) : messages
        if let data = try? JSONEncoder().encode(trimmed) {
            UserDefaults.standard.set(data, forKey: historyKey)
        }
    }
    func send() async {
        let text = input.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !text.isEmpty, !sending else { return }
        guard !settings.baseURL.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty,
              !settings.model.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty else {
            errorMessage = "请先在 AI 模型设置中填写接口地址与模型"
            return
        }
        input = ""
        messages.append(AIChatMessage(role: "user", content: text))
        sending = true
        errorMessage = nil
        defer { sending = false }
        persist()
        do {
            let reply = try await request(messages: messages)
            messages.append(AIChatMessage(role: "assistant", content: reply))
            persist()
        } catch {
            errorMessage = error.localizedDescription
        }
    }

    func clear() {
        messages = []
        errorMessage = nil
        UserDefaults.standard.removeObject(forKey: historyKey)
    }

    /// 导出当前对话为可分享文本
    func exportText() -> String {
        messages.map { msg in
            let speaker = msg.role == "user" ? "我" : "AI"
            return "\(speaker)：\(msg.content)"
        }.joined(separator: "\n\n")
    }

    private func request(messages: [AIChatMessage]) async throws -> String {
        var base = settings.baseURL.trimmingCharacters(in: .whitespacesAndNewlines)
        if !base.hasSuffix("/") { base += "/" }
        guard let url = URL(string: base + "chat/completions") else { throw AIChatError.invalidURL }
        var req = URLRequest(url: url)
        req.httpMethod = "POST"
        req.timeoutInterval = 60
        req.setValue("application/json", forHTTPHeaderField: "Content-Type")
        let key = settings.apiKey.trimmingCharacters(in: .whitespacesAndNewlines)
        if !key.isEmpty { req.setValue("Bearer \(key)", forHTTPHeaderField: "Authorization") }
        var payload: [[String: String]] = []
        let sys = settings.systemPrompt.trimmingCharacters(in: .whitespacesAndNewlines)
        if !sys.isEmpty { payload.append(["role": "system", "content": sys]) }
        for msg in messages { payload.append(["role": msg.role, "content": msg.content]) }
        let body: [String: Any] = ["model": settings.model, "messages": payload, "stream": false]
        req.httpBody = try JSONSerialization.data(withJSONObject: body)
        let (data, response) = try await URLSession.shared.data(for: req)
        guard let http = response as? HTTPURLResponse else { throw AIChatError.invalidResponse }
        guard (200..<300).contains(http.statusCode) else {
            let text = String(data: data, encoding: .utf8) ?? ""
            throw AIChatError.http(http.statusCode, String(text.prefix(200)))
        }
        guard let json = try? JSONSerialization.jsonObject(with: data) as? [String: Any],
              let choices = json["choices"] as? [[String: Any]],
              let first = choices.first,
              let message = first["message"] as? [String: Any],
              let content = message["content"] as? String else {
            throw AIChatError.invalidResponse
        }
        return content
    }
}

/// AI 对话页（OpenAI 兼容 chat/completions）
struct AIChatView: View {
    @StateObject private var model = AIChatModel()
    @State private var showShare = false

    var body: some View {
        VStack(spacing: 0) {
            ScrollView {
                LazyVStack(spacing: 10) {
                    if model.messages.isEmpty {
                        Text("配置 AI 模型后即可开始对话")
                            .font(.footnote).foregroundStyle(.secondary).padding(.top, 40)
                    }
                    ForEach(model.messages) { msg in
                        chatBubble(msg)
                    }
                    if model.sending {
                        HStack(spacing: 6) {
                            ProgressView().scaleEffect(0.8)
                            Text("AI 正在思考…").font(.caption2).foregroundStyle(.secondary)
                        }
                        .frame(maxWidth: .infinity, alignment: .leading)
                    }
                }
                .padding(14)
            }
            if let error = model.errorMessage {
                Text(error).font(.caption).foregroundStyle(.orange).padding(.horizontal, 12).padding(.bottom, 4)
            }
            HStack(spacing: 8) {
                TextField("向 AI 提问…", text: $model.input, axis: .vertical)
                    .lineLimit(1...4)
                    .textFieldStyle(.roundedBorder)
                Button { Task { await model.send() } } label: {
                    if model.sending { ProgressView().scaleEffect(0.7) } else {
                        Image(systemName: "paperplane.fill").foregroundStyle(BiliPalette.rose)
                    }
                }
                .disabled(model.sending || model.input.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty)
            }
            .padding(12)
        }
        .navigationTitle("AI 对话")
        .navigationBarTitleDisplayMode(.inline)
        .toolbar {
            ToolbarItemGroup(placement: .topBarTrailing) {
                Button {
                    showShare = true
                } label: {
                    Image(systemName: "square.and.arrow.up")
                }
                .disabled(model.messages.isEmpty)
                Button("清空") { model.clear() }.disabled(model.messages.isEmpty || model.sending)
            }
        }
        .sheet(isPresented: $showShare) {
            ShareSheet(items: [model.exportText()])
        }
    }

    private func chatBubble(_ msg: AIChatMessage) -> some View {
        HStack {
            if msg.role == "user" { Spacer(minLength: 40) }
            Text(msg.content)
                .font(.footnote)
                .padding(10)
                .background(msg.role == "user" ? BiliPalette.rose.opacity(0.18) : Color(.tertiarySystemFill), in: RoundedRectangle(cornerRadius: 12))
                .textSelection(.enabled)
                .contextMenu {
                    Button {
                        UIPasteboard.general.string = msg.content
                    } label: {
                        Label("复制内容", systemImage: "doc.on.doc")
                    }
                }
            if msg.role != "user" { Spacer(minLength: 40) }
        }
    }
}

/// AI 模型设置页（OpenAI / DeepSeek / Ollama 预设）
struct AISettingsView: View {
    @ObservedObject private var settings = AIChatSettings.shared
    @State private var testing = false
    @State private var testMessage: String?
    @State private var testOK: Bool?
    @State private var exportWithKey = false
    @State private var showShare = false
    @State private var backupStatus: String?

    var body: some View {
        Form {
            Section("模型接口") {
                TextField("接口地址（OpenAI 兼容 /v1）", text: $settings.baseURL)
                    .textInputAutocapitalization(.never)
                    .autocorrectionDisabled()
                SecureField("API Key", text: $settings.apiKey)
                TextField("模型名称", text: $settings.model)
                    .textInputAutocapitalization(.never)
                    .autocorrectionDisabled()
                TextField("系统提示词", text: $settings.systemPrompt, axis: .vertical)
                    .lineLimit(2...5)
            }
            Section("预设") {
                Button("OpenAI（gpt-4o-mini）") {
                    settings.baseURL = "https://api.openai.com/v1"
                    settings.model = "gpt-4o-mini"
                }
                Button("DeepSeek（deepseek-chat）") {
                    settings.baseURL = "https://api.deepseek.com/v1"
                    settings.model = "deepseek-chat"
                }
                Button("Ollama 本地（llama3.1）") {
                    settings.baseURL = "http://localhost:11434/v1"
                    settings.model = "llama3.1"
                }
            }
            Section("连接测试") {
                Button {
                    Task { await testConnection() }
                } label: {
                    HStack(spacing: 8) {
                        if testing { ProgressView().scaleEffect(0.7) }
                        Text(testing ? "测试中…" : "测试连接")
                    }
                }
                .disabled(testing || settings.baseURL.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty || settings.model.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty)
                if let testMessage {
                    Text(testMessage)
                        .font(.caption)
                        .foregroundStyle(testOK == true ? Color.green : Color.red)
                }
            }
            Section("配置备份") {
                Toggle("导出时包含 API Key", isOn: $exportWithKey)
                Button {
                    showShare = true
                } label: {
                    Label("分享 AI 配置 JSON", systemImage: "square.and.arrow.up")
                }
                Button {
                    guard let text = UIPasteboard.general.string else {
                        backupStatus = "剪贴板为空"
                        return
                    }
                    if let error = settings.importJSON(text) {
                        backupStatus = "导入失败：\(error)"
                    } else {
                        backupStatus = "已从剪贴板导入 AI 配置"
                    }
                } label: {
                    Label("从剪贴板导入配置", systemImage: "doc.on.clipboard")
                }
                if let backupStatus {
                    Text(backupStatus).font(.caption).foregroundStyle(.secondary)
                }
            }
            Section("说明") {
                Text("API Key 仅保存在本机 UserDefaults，不会随设置备份导出。接口需兼容 /chat/completions。")
                    .font(.caption2).foregroundStyle(.secondary)
            }
        }
        .navigationTitle("AI 模型设置")
        .navigationBarTitleDisplayMode(.inline)
        .sheet(isPresented: $showShare) {
            ShareSheet(items: [settings.exportJSON(includeAPIKey: exportWithKey)])
        }
    }

    @MainActor
    private func testConnection() async {
        let base = settings.baseURL.trimmingCharacters(in: .whitespacesAndNewlines)
        let model = settings.model.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !base.isEmpty, !model.isEmpty else {
            testOK = false
            testMessage = "请填写接口地址与模型名称"
            return
        }
        var endpoint = base
        if !endpoint.hasSuffix("/") { endpoint += "/" }
        guard let url = URL(string: endpoint + "chat/completions") else {
            testOK = false
            testMessage = "AI 接口地址无效"
            return
        }
        testing = true
        testOK = nil
        testMessage = "正在连接 \(model)…"
        defer { testing = false }
        do {
            var req = URLRequest(url: url)
            req.httpMethod = "POST"
            req.timeoutInterval = 20
            req.setValue("application/json", forHTTPHeaderField: "Content-Type")
            let key = settings.apiKey.trimmingCharacters(in: .whitespacesAndNewlines)
            if !key.isEmpty { req.setValue("Bearer \(key)", forHTTPHeaderField: "Authorization") }
            let body: [String: Any] = [
                "model": model,
                "messages": [["role": "user", "content": "ping"]],
                "stream": false,
                "max_tokens": 1
            ]
            req.httpBody = try JSONSerialization.data(withJSONObject: body)
            let (data, response) = try await URLSession.shared.data(for: req)
            guard let http = response as? HTTPURLResponse else {
                testOK = false
                testMessage = "AI 返回格式无法解析"
                return
            }
            if (200..<300).contains(http.statusCode) {
                if let json = try? JSONSerialization.jsonObject(with: data) as? [String: Any], json["choices"] != nil {
                    testOK = true
                    testMessage = "连接成功：\(model) 可用"
                } else {
                    testOK = false
                    testMessage = "接口可达但返回不是 chat/completions 格式（HTTP \(http.statusCode)）"
                }
            } else {
                let responseText = String(data: data, encoding: .utf8) ?? ""
                testOK = false
                testMessage = "连接失败（HTTP \(http.statusCode)）：\(String(responseText.prefix(160)))"
            }
        } catch {
            testOK = false
            testMessage = "连接失败：\(error.localizedDescription)"
        }
    }
}
