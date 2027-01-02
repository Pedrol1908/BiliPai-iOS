import Foundation

/// 上游 settings/AssistantIntelligentUi.kt 的 Swift 对照：助手智能 UI 规范（JSON <=6000 字符、最多 8 项、7 种动作类型、bvid ^BV{6,16}$、5 个个人页目标、色调同义词与 9 种草稿类型默认标题）。
let ASSISTANT_INTELLIGENT_UI_MAX_ITEMS = 8
let ASSISTANT_INTELLIGENT_UI_MAX_JSON_CHARS = 6_000
let ASSISTANT_VALID_BVID_PATTERN = "^BV[0-9A-Za-z]{6,16}$"
let ASSISTANT_ALLOWED_PERSONAL_PAGE_TARGETS: Set<String> = ["history", "favorite", "following", "liked_videos", "favorite_folder"]

func parseIntelligentUiToneSpec(_ raw: String) -> String {
    switch raw.lowercased() {
    case "accent", "primary": return "ACCENT"
    case "positive", "success", "good", "ok": return "POSITIVE"
    case "warning", "warn", "caution": return "WARNING"
    case "info", "tip": return "INFO"
    default: return "NEUTRAL"
    }
}

func parseIntelligentUiTimeSecondsSpec(_ raw: String) -> Int64? {
    let trimmed = raw.trimmingCharacters(in: .whitespacesAndNewlines)
    if trimmed.isEmpty { return nil }
    if let value = Int64(trimmed), value >= 0 { return value }
    let parts = trimmed.split(separator: ":").map(String.init).compactMap { Int64($0) }
    if parts.count == 2, parts[1] < 60 { return parts[0] * 60 + parts[1] }
    if parts.count == 3, parts[1] < 60, parts[2] < 60 { return parts[0] * 3600 + parts[1] * 60 + parts[2] }
    return nil
}

func resolveIntelligentUiTypeNameSpec(_ raw: String) -> String? {
    let type = raw.trimmingCharacters(in: .whitespacesAndNewlines).lowercased()
    switch type {
    case "metrics", "stats", "kpi": return "METRICS"
    case "comparison", "compare", "options": return "COMPARISON"
    case "checklist", "steps", "todo": return "CHECKLIST"
    case "bar_chart", "chart", "bars": return "BAR_CHART"
    case "callout", "tip", "notice", "card": return "CALLOUT"
    case "action_group", "actions", "quick_actions": return "ACTION_GROUP"
    case "timeline", "chapters", "moments": return "TIMELINE"
    default: return nil
    }
}

func defaultIntelligentUiTitleSpec(_ typeName: String) -> String {
    switch typeName {
    case "METRICS": return "关键参数"
    case "COMPARISON": return "方案对比"
    case "CHECKLIST": return "操作清单"
    case "BAR_CHART": return "数据对比"
    case "CALLOUT": return "提示"
    case "ACTION_GROUP": return "快捷操作"
    case "TIMELINE": return "时间线"
    default: return "提示"
    }
}

func isValidIntelligentUiBvidSpec(_ bvid: String) -> Bool {
    bvid.range(of: ASSISTANT_VALID_BVID_PATTERN, options: .regularExpression) != nil
}

struct IntelligentUiParseGuardSpec: Equatable {
    var accepted: Bool
    var rejectedReason: String?
    var typeName: String?
}

func resolveIntelligentUiParseGuardSpec(rawJson: String, containsSecret: Bool) -> IntelligentUiParseGuardSpec {
    let trimmed = rawJson.trimmingCharacters(in: .whitespacesAndNewlines)
    if trimmed.isEmpty { return IntelligentUiParseGuardSpec(accepted: false, rejectedReason: "EMPTY", typeName: nil) }
    if trimmed.count > ASSISTANT_INTELLIGENT_UI_MAX_JSON_CHARS { return IntelligentUiParseGuardSpec(accepted: false, rejectedReason: "TOO_LONG", typeName: nil) }
    if containsSecret { return IntelligentUiParseGuardSpec(accepted: false, rejectedReason: "SECRET", typeName: nil) }
    guard let data = trimmed.data(using: .utf8), let obj = try? JSONSerialization.jsonObject(with: data) as? [String: Any] else {
        return IntelligentUiParseGuardSpec(accepted: false, rejectedReason: "NOT_OBJECT", typeName: nil)
    }
    let rawType = (obj["type"] ?? obj["component"] ?? obj["kind"]) as? String ?? ""
    let typeName = resolveIntelligentUiTypeNameSpec(rawType)
    return IntelligentUiParseGuardSpec(accepted: typeName != nil, rejectedReason: typeName == nil ? "UNKNOWN_TYPE" : nil, typeName: typeName)
}