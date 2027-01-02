import Foundation

/// 上游 dynamic/components/DynamicCard.kt 的 Swift 对照：动态卡片模型（6 行正文上限、展示状态默认值、导航/交互动作键、Opus 块可选中正文拼接（有序列表 1. 无序 •、跳过分隔/图片/链接卡））。
let DYNAMIC_FEED_TEXT_MAX_LINES = 6

struct DynamicCardPresentationSpec: Equatable {
    var isDetail: Bool = false
    var isLiked: Bool = false
    var likeOverride: Bool? = nil
    var forwardCountDelta: Int = 0
    var detailImageLayout: String = "EXPANDED"
    var allowCopyFullText: Bool = false
    var showDisputeWarning: Bool? = nil
}

enum OpusContentBlockSpec: Equatable {
    case text(String)
    case heading(String)
    case quote(String)
    case listBlock(items: [String], ordered: Bool)
    case code(String)
    case divider
    case image
    case linkCard
}

func buildOpusSelectableBodyTextSpec(blocks: [OpusContentBlockSpec], normalizeDynamicBodyText: (String) -> String) -> String {
    var parts: [String] = []
    for block in blocks {
        switch block {
        case .text(let raw):
            let normalized = normalizeDynamicBodyText(raw)
            if !normalized.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty { parts.append(normalized) }
        case .heading(let raw):
            let trimmed = raw.trimmingCharacters(in: .whitespacesAndNewlines)
            if !trimmed.isEmpty { parts.append(trimmed) }
        case .quote(let raw):
            let trimmed = raw.trimmingCharacters(in: .whitespacesAndNewlines)
            if !trimmed.isEmpty { parts.append(trimmed) }
        case .listBlock(let items, let ordered):
            let joined = items.enumerated().map { index, item in
                ordered ? "\(index + 1). \(item)" : "• \(item)"
            }.joined(separator: "\n")
            if !joined.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty { parts.append(joined) }
        case .code(let raw):
            if !raw.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty { parts.append(raw) }
        case .divider, .image, .linkCard:
            break
        }
    }
    return parts.joined(separator: "\n")
}