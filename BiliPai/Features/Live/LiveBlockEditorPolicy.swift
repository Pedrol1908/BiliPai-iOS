import Foundation

/// 上游 live/LiveBlockEditor.kt 的 Swift 对照：直播屏蔽词编辑器（按字段类型标题/昵称/内容编辑、空白校验、写入过滤规则与状态提示、取消透传）。
enum LiveBlockField: String, CaseIterable, Equatable {
    case title = "TITLE", nickname = "NICKNAME", content = "CONTENT"

    var actionLabel: String {
        switch self {
        case .title: return "屏蔽标题关键词"
        case .nickname: return "屏蔽昵称关键词"
        case .content: return "屏蔽弹幕关键词"
        }
    }
}

func resolveLiveBlockEditorSubmission(field: LiveBlockField, rawText: String, existing: [String]) -> (accepted: Bool, value: String, message: String?) {
    let trimmed = rawText.trimmingCharacters(in: .whitespacesAndNewlines)
    if trimmed.isEmpty { return (false, "", "请输入要屏蔽的内容") }
    if existing.contains(where: { $0 == trimmed }) { return (false, trimmed, "该关键词已存在") }
    return (true, trimmed, nil)
}

func resolveLiveBlockFieldOptions() -> [LiveBlockField] { LiveBlockField.allCases }
func shouldDismissLiveBlockEditorAfterSave(_ accepted: Bool) -> Bool { accepted }