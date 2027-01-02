import Foundation

/// 上游 settings/SettingsAssistantRegistry.kt 的 Swift 对照：设置助手原生设置注册表（5 种值类型、浮点 0..4 位与 0.00 裁剪、贝塞尔 4 参 0..1 格式化、单位后缀去除、速度档归一 0.5/0.75/1.0/1.25/1.5/2.0 与 21 个敏感设置关键词拦截）。
let SENSITIVE_SETTING_KEYWORDS: [String] = [
    "privacy.", "privacy_lock", "lock_pin", "biometric", "fingerprint", "passcode", "pin_code", "password",
    "secret", "api_key", "apikey", "cookie", "sessdata", "bili_jct", "token",
    "webdav", "login_activity", "account", "clear_cache", "clear_history",
]
let SETTINGS_ASSISTANT_SELF_SETTING_ID = "settings.assistant"

func formatCanonicalFloatSpec(_ value: Double, decimals: Int) -> String {
    let safeDecimals = min(max(decimals, 0), 4)
    let zeroFixed = abs(value) < 1e-6 ? 0.0 : value
    if safeDecimals == 0 { return String(Int(zeroFixed.rounded())) }
    return String(format: "%.\(safeDecimals)f", zeroFixed)
}

func formatCanonicalBezierSpec(x1: Float, y1: Float, x2: Float, y2: Float) -> String {
    String(format: "%.2f, %.2f, %.2f, %.2f", min(max(x1, 0), 1), min(max(y1, 0), 1), min(max(x2, 0), 1), min(max(y2, 0), 1))
}

func stripNumericUnitSuffixSpec(_ raw: String, preferredUnit: String) -> String {
    var s = raw.trimmingCharacters(in: .whitespacesAndNewlines)
    let unit = preferredUnit.trimmingCharacters(in: .whitespacesAndNewlines)
    if !unit.isEmpty && s.lowercased().hasSuffix(unit.lowercased()) {
        s = String(s.dropLast(unit.count)).trimmingCharacters(in: .whitespacesAndNewlines)
    }
    let commonSuffixes = ["毫秒", "ms", "秒", "sec", "s", "倍", "x", "列", "%", "dp", "px"]
    for suffix in commonSuffixes where s.lowercased().hasSuffix(suffix.lowercased()) {
        s = String(s.dropLast(suffix.count)).trimmingCharacters(in: .whitespacesAndNewlines)
        break
    }
    return s
}

func isSensitiveSettingIdSpec(_ settingId: String) -> Bool {
    let lower = settingId.trimmingCharacters(in: .whitespacesAndNewlines).lowercased()
    if lower.isEmpty { return true }
    if lower == SETTINGS_ASSISTANT_SELF_SETTING_ID { return true }
    return SENSITIVE_SETTING_KEYWORDS.contains(where: { lower.contains($0) })
}

func normalizeSpeedRawSpec(_ speed: Float) -> String {
    switch speed {
    case ...0.625: return "0.5"
    case ...0.875: return "0.75"
    case ...1.125: return "1.0"
    case ...1.375: return "1.25"
    case ...1.75: return "1.5"
    default: return "2.0"
    }
}

func normalizeNativeBooleanValueSpec(_ raw: String) -> (canonical: String, label: String)? {
    switch raw.trimmingCharacters(in: .whitespacesAndNewlines).lowercased() {
    case "true", "1", "on", "开启", "开": return ("true", "开启")
    case "false", "0", "off", "关闭", "关": return ("false", "关闭")
    default: return nil
    }
}