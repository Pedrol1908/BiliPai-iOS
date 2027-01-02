import Foundation

/// 上游 settings/AssistantPersonalContextPolicy.kt 的 Swift 对照：助手个人上下文（3600 字符/30 样本上限、5 类来源、2 粒度与 7/30 天窗口、隐私/未登录门控、本机/外部端点提示与附件芯片文案）。
let MAX_PERSONAL_CONTEXT_MODEL_CHARS = 3_600
let MAX_PERSONAL_CONTEXT_SAMPLE_ITEMS = 30

enum PersonalContextSourceSpec: String, Equatable, CaseIterable {
    case watchHistory = "WATCH_HISTORY", dynamicDigest = "DYNAMIC_DIGEST", favoriteFolders = "FAVORITE_FOLDERS", followings = "FOLLOWINGS", likedVideos = "LIKED_VIDEOS"

    var title: String {
        switch self {
        case .watchHistory: return "观看历史"
        case .dynamicDigest: return "动态日报"
        case .favoriteFolders: return "公开收藏夹"
        case .followings: return "个人关注"
        case .likedVideos: return "近期点赞"
        }
    }
    var shortLabel: String { title }
    var descriptionText: String {
        switch self {
        case .watchHistory: return "本地汇总观看频次、完播率、活跃时段与未看完长视频"
        case .dynamicDigest: return "按本地日期汇总今天的关注动态，可审阅视频和图文节选"
        case .favoriteFolders: return "仅读取公开收藏夹（自动排除私密收藏夹），梳理结构与待看清单"
        case .followings: return "汇总关注分组规模与近期关注分布，解读信息源结构"
        case .likedVideos: return "统计近期点赞视频的分区偏好、时长倾向与高频创作者"
        }
    }
}

enum PersonalContextGranularitySpec: String, Equatable, CaseIterable {
    case summaryOnly = "SUMMARY_ONLY", scopedSample = "SCOPED_SAMPLE"
    var shortLabel: String { self == .summaryOnly ? "统计摘要" : "含样本明细" }
}

enum PersonalContextHistoryWindowSpec: String, Equatable, CaseIterable {
    case last7Days = "LAST_7_DAYS", last30Days = "LAST_30_DAYS"
    var days: Int { self == .last7Days ? 7 : 30 }
    var title: String { self == .last7Days ? "近 7 天" : "近 30 天" }
}

func parsePersonalContextSourceArg(_ raw: String) -> PersonalContextSourceSpec? {
    switch raw.trimmingCharacters(in: .whitespacesAndNewlines).lowercased() {
    case "dynamic_digest": return .dynamicDigest
    case "watch_history", "history": return .watchHistory
    case "favorite_folders", "favorites", "favorite": return .favoriteFolders
    case "followings", "following": return .followings
    case "liked_videos", "likes", "liked": return .likedVideos
    default: return nil
    }
}

func parsePersonalContextWindowArg(_ raw: String?) -> PersonalContextHistoryWindowSpec {
    switch (raw ?? "").trimmingCharacters(in: .whitespacesAndNewlines).lowercased() {
    case "7d", "last_7_days", "7": return .last7Days
    default: return .last30Days
    }
}

func evaluatePersonalContextAccessSpec(isLoggedIn: Bool, privacyLocked: Bool) -> String {
    if privacyLocked { return "PRIVACY_LOCKED" }
    return isLoggedIn ? "ALLOWED" : "NOT_LOGGED_IN"
}

func resolvePersonalContextEndpointNoticeSpec(endpoint: String, isLocal: Bool) -> (isLocal: Bool, hostLabel: String, summary: String, detail: String) {
    let trimmed = endpoint.trimmingCharacters(in: .whitespacesAndNewlines)
    var host = URL(string: trimmed)?.host ?? ""
    if host.isEmpty { host = "未配置端点" }
    if isLocal {
        return (true, host, "仅在本机处理（\(host)）", "当前为本机回环模型，所选个人数据摘要不会离开当前设备。")
    }
    return (false, host, "将发往外部服务商（\(host)）", "统计摘要不含单条记录，选择明细后可在发送前逐条剔除。")
}

struct PersonalContextAttachmentSpec: Equatable {
    var source: PersonalContextSourceSpec
    var granularity: PersonalContextGranularitySpec
    var scopeLabel: String
    var sampleIds: [String]
    var includedSampleIds: Set<String>

    var includedSampleCount: Int { sampleIds.filter { includedSampleIds.contains($0) }.count }

    var chipLabel: String {
        var parts = [source.shortLabel]
        if !scopeLabel.isEmpty && scopeLabel != source.shortLabel { parts.append(scopeLabel) }
        parts.append(granularity.shortLabel)
        return parts.joined(separator: " · ")
    }

    var turnBadgeLabel: String {
        var text = "已附带：\(source.shortLabel)"
        if !scopeLabel.isEmpty && scopeLabel != source.shortLabel { text += "（\(scopeLabel)）" }
        text += " · \(granularity.shortLabel)"
        if granularity == .scopedSample { text += " \(includedSampleCount)条" }
        return text
    }
}

func togglePersonalContextSampleItem(_ spec: PersonalContextAttachmentSpec, itemId: String) -> PersonalContextAttachmentSpec {
    var next = spec
    if next.includedSampleIds.contains(itemId) { next.includedSampleIds.remove(itemId) } else { next.includedSampleIds.insert(itemId) }
    return next
}