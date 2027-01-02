import Foundation

/// 上游 settings/screen/CustomPushSettingsScreen.kt 的 Swift 对照：自定义推送设置（推送令牌预览脱敏：长度 <=16 原样返回，否则前 8 + 省略号 + 后 6）。
let CUSTOM_PUSH_TOKEN_MASK_MIN_LENGTH = 17

func maskCustomPushTokenPreview(_ raw: String) -> String {
    let trimmed = raw.trimmingCharacters(in: .whitespacesAndNewlines)
    if trimmed.count <= 16 { return trimmed }
    return String(trimmed.prefix(8)) + "…" + String(trimmed.suffix(6))
}

func isValidCustomPushEndpoint(_ endpoint: String) -> Bool {
    let trimmed = endpoint.trimmingCharacters(in: .whitespacesAndNewlines)
    guard let url = URL(string: trimmed) else { return false }
    return url.scheme == "https" && !(url.host ?? "").isEmpty
}