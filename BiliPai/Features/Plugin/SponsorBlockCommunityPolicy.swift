import Foundation

/// 上游 SponsorBlockCommunityPolicy.kt 的 Swift 对照：分类行为/说明/颜色/允许动作、服务器 URL 规范化、用户 ID 校验与数据源模式。
enum SponsorBlockSegmentBehavior: String, Codable, CaseIterable, Equatable {
    case automatic = "AUTOMATIC"
    case skipOnce = "SKIP_ONCE"
    case manual = "MANUAL"
    case markerOnly = "MARKER_ONLY"
    case disabled = "DISABLED"

    var label: String {
        switch self { case .automatic: return "总是跳过"; case .skipOnce: return "跳过一次"; case .manual: return "手动跳过"; case .markerOnly: return "仅显示"; case .disabled: return "忽略" }
    }
}

enum SponsorBlockDataSourceMode: String, Codable, CaseIterable, Equatable {
    case hybrid = "HYBRID"
    case localOnly = "LOCAL_ONLY"
    case remoteOnly = "REMOTE_ONLY"

    var label: String {
        switch self { case .hybrid: return "远程优先"; case .localOnly: return "仅本地引擎"; case .remoteOnly: return "仅远程服务器" }
    }
    var description: String {
        switch self {
        case .hybrid: return "优先使用社区片段，保留未冲突的本地标注和规则。远程无结果时启用本地识别"
        case .localOnly: return "完全脱离外部服务器：使用本地标注、UP 规则，以及章节/AI总结/评论/字幕/弹幕本地推断"
        case .remoteOnly: return "仅使用社区服务器查询与提交片段"
        }
    }
}

struct SponsorBlockCategorySetting: Equatable {
    let category: String
    let title: String
    let description: String
    let behavior: SponsorBlockSegmentBehavior
    let defaultColorHex: String
    let allowedActionTypes: [String]
}

struct SponsorBlockConfig: Equatable {
    var dataSourceMode: SponsorBlockDataSourceMode = .remoteOnly
    var communityTrackingEnabled: Bool = false
    var userId: String = ""
    var serverBaseUrl: String = SponsorBlockCommunityPolicy.defaultBaseUrl
    var behaviors: [String: String] = [:]
    var fallbackBehavior: SponsorBlockSegmentBehavior = .automatic
    var minimumSegmentDurationSeconds: Float = 0
    var categoryColorHex: [String: String] = [:]
    var fallbackServerBaseUrls: [String] = []
    var dailySummaryNotificationEnabled: Bool = false
    var dailySummaryNotificationPrefix: String = ""
    static let defaultDailySummaryPrefix = "今天为你跳过"
    func behaviorFor(_ category: String) -> SponsorBlockSegmentBehavior {
        SponsorBlockCommunityPolicy.resolveSponsorBlockSegmentBehavior(category: category, rawBehaviors: behaviors, fallback: fallbackBehavior)
    }
}

enum SponsorBlockCommunityPolicy {
    static let defaultBaseUrl = "https://sponsor.ajay.app"

    static func defaultSponsorBlockCategoryBehaviors(autoSkip: Bool = true, skipSponsor: Bool = true, skipIntro: Bool = true, skipOutro: Bool = true, skipInteraction: Bool = true) -> [String: SponsorBlockSegmentBehavior] {
        let fallback: SponsorBlockSegmentBehavior = autoSkip ? .automatic : .manual
        var result: [String: SponsorBlockSegmentBehavior] = [:]
        for category in SponsorCategory.allSkipCategories {
            switch category {
            case SponsorCategory.sponsor: result[category] = skipSponsor ? fallback : .disabled
            case SponsorCategory.intro: result[category] = skipIntro ? fallback : .disabled
            case SponsorCategory.outro: result[category] = skipOutro ? fallback : .disabled
            case SponsorCategory.interaction: result[category] = skipInteraction ? fallback : .disabled
            default: result[category] = fallback
            }
        }
        return result
    }

    static func resolveSponsorBlockSegmentBehavior(category: String, rawBehaviors: [String: String], fallback: SponsorBlockSegmentBehavior) -> SponsorBlockSegmentBehavior {
        guard let raw = rawBehaviors[category] else { return fallback }
        return SponsorBlockSegmentBehavior.allCases.first { $0.rawValue == raw } ?? fallback
    }

    static func resolveSponsorBlockCategorySettings(config: SponsorBlockConfig) -> [SponsorBlockCategorySetting] {
        SponsorCategory.allCategories.map { category in
            SponsorBlockCategorySetting(category: category, title: SponsorCategory.getCategoryName(category), description: resolveSponsorBlockCategoryDescription(category: category), behavior: config.behaviorFor(category), defaultColorHex: defaultSponsorBlockCategoryColor(category: category), allowedActionTypes: sponsorBlockAllowedActionTypes(category: category))
        }
    }

    static func resolveSponsorBlockCategoryDescription(category: String) -> String {
        switch category {
        case SponsorCategory.sponsor: return "付费推广与口播恰饭"
        case SponsorCategory.selfpromo: return "关注、点赞、商品或创作者推广"
        case SponsorCategory.intro: return "无实际内容的开场或过场动画"
        case SponsorCategory.outro: return "鸣谢、结束画面与片尾"
        case SponsorCategory.interaction: return "一键三连、关注等互动提醒"
        case SponsorCategory.preview: return "内容预告、回顾与重复片段"
        case SponsorCategory.filler: return "与正片无关的填充或跑题内容"
        case SponsorCategory.exclusiveAccess: return "整段标记为独家访问、品牌合作或抢先体验"
        case SponsorCategory.padding: return "前黑、后黑等无内容填充"
        case SponsorCategory.musicOfftopic: return "音乐视频中的非音乐内容"
        case SponsorCategory.jumpscare: return "突发高音量、跳脸或意外惊吓"
        case SponsorCategory.poiHighlight: return "精彩时刻或重点位置，仅作进度提示"
        default: return "社区标注的可选片段"
        }
    }

    static func normalizeSponsorBlockServerUrl(_ raw: String) -> String? {
        var value = raw.trimmingCharacters(in: .whitespacesAndNewlines)
        while value.hasSuffix("/") { value.removeLast() }
        if value.isEmpty { return nil }
        guard let components = URLComponents(string: value), let scheme = components.scheme?.lowercased(), scheme == "http" || scheme == "https", let host = components.host, !host.isEmpty else { return nil }
        if components.query != nil || components.fragment != nil || components.user != nil || components.password != nil { return nil }
        if components.path.isEmpty || components.path == "/" { return value + "/api" }
        return value
    }

    static func resolveSponsorBlockServerUrl(_ raw: String) -> String {
        guard let url = normalizeSponsorBlockServerUrl(raw) else { return defaultBaseUrl }
        if url == "https://bsbsb.top/api" || url == "https://www.bsbsb.top/api" { return defaultBaseUrl }
        return url
    }

    static func generateSponsorBlockUserId() -> String { UUID().uuidString.replacingOccurrences(of: "-", with: "") }

    static func validateSponsorBlockUserId(_ value: String) -> String? {
        let normalized = value.trimmingCharacters(in: .whitespacesAndNewlines)
        if normalized.count < 30 { return "用户 ID 至少需要 30 个字符" }
        if !normalized.allSatisfy({ $0.isLetter || $0.isNumber }) { return "用户 ID 只能包含字母和数字" }
        return nil
    }

    static func defaultSponsorBlockCategoryColor(category: String) -> String {
        switch category {
        case SponsorCategory.sponsor: return "#00D400"
        case SponsorCategory.selfpromo: return "#FFFF00"
        case SponsorCategory.exclusiveAccess: return "#008A5C"
        case SponsorCategory.interaction: return "#CC00FF"
        case SponsorCategory.poiHighlight: return "#FF1684"
        case SponsorCategory.intro: return "#00FFFF"
        case SponsorCategory.outro: return "#0202ED"
        case SponsorCategory.preview: return "#008FD6"
        case SponsorCategory.padding: return "#222222"
        case SponsorCategory.filler: return "#7300FF"
        case SponsorCategory.musicOfftopic: return "#FF9900"
        case SponsorCategory.jumpscare: return "#D32F2F"
        default: return "#FDE68A"
        }
    }

    static func sponsorBlockAllowedActionTypes(category: String) -> [String] {
        switch category {
        case SponsorCategory.sponsor, SponsorCategory.selfpromo: return ["skip", "mute", "full"]
        case SponsorCategory.exclusiveAccess: return ["full"]
        case _ where SponsorCategory.aigcCategories.contains(category): return [SponsorActionType.full]
        case SponsorCategory.poiHighlight: return ["poi"]
        case SponsorCategory.interaction, SponsorCategory.intro, SponsorCategory.outro, SponsorCategory.preview, SponsorCategory.filler: return ["skip", "mute"]
        case SponsorCategory.padding, SponsorCategory.musicOfftopic: return ["skip"]
        case SponsorCategory.jumpscare: return ["mute"]
        default: return ["skip"]
        }
    }

    static func resolveSponsorBlockDataSourceMode(rawValue: String) -> SponsorBlockDataSourceMode {
        SponsorBlockDataSourceMode.allCases.first { $0.rawValue.caseInsensitiveCompare(rawValue) == .orderedSame } ?? .remoteOnly
    }

    static func shouldUploadSponsorBlockView(config: SponsorBlockConfig) -> Bool {
        config.dataSourceMode != .localOnly && config.communityTrackingEnabled && !config.userId.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty
    }

    static func isValidSponsorSegmentDraft(_ draft: SponsorSegmentDraft, durationMs: Int64) -> Bool {
        if !SponsorCategory.allCategories.contains(draft.category) { return false }
        if !sponsorBlockAllowedActionTypes(category: draft.category).contains(draft.actionType) { return false }
        if draft.actionType == SponsorActionType.full { return draft.startMs == 0 && draft.endMs == 0 }
        if draft.startMs < 0 || draft.startMs >= durationMs || draft.endMs > durationMs { return false }
        if draft.actionType == SponsorActionType.poi { return draft.endMs == draft.startMs }
        return draft.endMs > draft.startMs
    }
}