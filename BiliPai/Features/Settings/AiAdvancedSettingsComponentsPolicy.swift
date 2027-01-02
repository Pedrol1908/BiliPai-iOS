import Foundation

/// 上游 settings/AiAdvancedSettingsComponents.kt 的 Swift 对照：AI 高级参数（温度/TopP/最大输出/超时/自定义头/额外 JSON/备注 7 项覆盖计数与额外 JSON 对象校验）。
struct AiAdvancedOverrideSpec: Equatable {
    var activeOverrideCount: Int
    var hasExtraJsonError: Bool
    var canExpand: Bool
}

func isValidAiExtraBodyJson(_ raw: String) -> Bool {
    let trimmed = raw.trimmingCharacters(in: .whitespacesAndNewlines)
    if trimmed.isEmpty { return true }
    guard let data = trimmed.data(using: .utf8) else { return false }
    guard let obj = try? JSONSerialization.jsonObject(with: data, options: []) else { return false }
    return obj is [String: Any]
}

func resolveAiAdvancedOverrideSpec(customTemperatureText: String, topPText: String, maxOutputTokensText: String, timeoutSeconds: Int?, customHeadersText: String, extraBodyJson: String, notes: String) -> AiAdvancedOverrideSpec {
    let flags = [
        !customTemperatureText.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty,
        !topPText.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty,
        !maxOutputTokensText.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty,
        timeoutSeconds != nil,
        !customHeadersText.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty,
        !extraBodyJson.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty,
        !notes.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty,
    ]
    return AiAdvancedOverrideSpec(activeOverrideCount: flags.filter { $0 }.count, hasExtraJsonError: !isValidAiExtraBodyJson(extraBodyJson), canExpand: true)
}