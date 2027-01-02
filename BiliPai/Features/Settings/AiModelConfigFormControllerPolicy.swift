import Foundation

/// 上游 settings/AiModelConfigFormController.kt 的 Swift 对照：AI 模型配置表单控制器（18 个可编辑字段、busy=saving/testing/fetching、密钥默认隐藏与加载配置时清空密钥/模型列表）。
struct AiModelConfigFormSpec: Equatable {
    var editingProfileId: String
    var profileName: String
    var provider: String
    var apiFormat: String
    var endpoint: String
    var fallbackEndpointsText: String
    var model: String
    var savedModelCount: Int
    var apiKey: String
    var showApiKey: Bool
    var customHeadersText: String
    var customTemperatureText: String
    var topPText: String
    var maxOutputTokensText: String
    var timeoutSeconds: Int?
    var extraBodyJson: String
    var notes: String
    var busy: Bool
}

func resolveAiModelConfigFormSpecForProfile(profileId: String, name: String, provider: String, apiFormat: String, endpoint: String, fallbackEndpoints: [String], model: String, savedModels: [String], customHeaders: [String: String], customTemperature: Double?, topP: Double?, maxOutputTokens: Int?, timeoutSeconds: Int?, extraBodyJson: String, notes: String, saving: Bool, testing: Bool, fetchingModels: Bool) -> AiModelConfigFormSpec {
    let headersText = customHeaders.sorted { $0.key < $1.key }.map { "\($0.key): \($0.value)" }.joined(separator: "\n")
    return AiModelConfigFormSpec(editingProfileId: profileId, profileName: name, provider: provider, apiFormat: apiFormat, endpoint: endpoint, fallbackEndpointsText: fallbackEndpoints.joined(separator: "\n"), model: model, savedModelCount: savedModels.count, apiKey: "", showApiKey: false, customHeadersText: headersText, customTemperatureText: customTemperature.map { String($0) } ?? "", topPText: topP.map { String($0) } ?? "", maxOutputTokensText: maxOutputTokens.map { String($0) } ?? "", timeoutSeconds: timeoutSeconds, extraBodyJson: extraBodyJson, notes: notes, busy: saving || testing || fetchingModels)
}

func isAiModelConfigSaveEnabled(form: AiModelConfigFormSpec) -> Bool {
    !form.busy && !form.profileName.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty && !form.endpoint.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty && !form.model.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty
}