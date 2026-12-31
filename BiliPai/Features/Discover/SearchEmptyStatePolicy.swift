import Foundation

/// 上游 SearchEmptyStatePolicy.kt 的 Swift 对照：搜索空结果原因、文案与主操作。
enum SearchEmptyStateReason: Equatable {
    case none, noResults, filteredOut
}

struct SearchEmptyStateCopy: Equatable {
    let title: String
    let subtitle: String
}

enum SearchEmptySearchType: Equatable {
    case all, video, up, bangumi, mediaFt, live, article, other
}

enum SearchEmptyPrimaryAction: Equatable {
    case retrySearch, resetFilters
}

enum SearchEmptyStatePolicy {
    static func resolveReason(rawResultCount: Int, visibleResultCount: Int) -> SearchEmptyStateReason {
        if visibleResultCount > 0 { return .none }
        if rawResultCount > 0 { return .filteredOut }
        return .noResults
    }

    static func resolveCopy(reason: SearchEmptyStateReason, searchType: SearchEmptySearchType) -> SearchEmptyStateCopy {
        if reason == .filteredOut {
            return SearchEmptyStateCopy(title: "结果已被过滤", subtitle: "当前结果被屏蔽规则隐藏，请调整过滤设置后重试")
        }
        let title: String
        switch searchType {
        case .all: title = "未找到相关内容"
        case .video: title = "未找到相关视频"
        case .up: title = "未找到相关UP主"
        case .bangumi: title = "未找到相关番剧"
        case .mediaFt: title = "未找到相关影视"
        case .live: title = "未找到相关直播间"
        case .article: title = "未找到相关专栏"
        case .other: title = "未找到相关内容"
        }
        return SearchEmptyStateCopy(title: title, subtitle: "试试其他关键词或调整筛选条件")
    }

    static func resolvePrimaryAction(reason: SearchEmptyStateReason, searchType: SearchEmptySearchType, hasActiveVideoFilters: Bool) -> SearchEmptyPrimaryAction {
        let supportsVideoFilters = searchType == .all || searchType == .video
        if supportsVideoFilters && hasActiveVideoFilters && reason != .none {
            return .resetFilters
        }
        return .retrySearch
    }

    static func externalVideoSearchURL(reason: SearchEmptyStateReason, type: SearchEmptySearchType, query: String) -> String? {
        let trimmed = query.trimmingCharacters(in: .whitespacesAndNewlines)
        guard reason == .noResults, !trimmed.isEmpty, type == .all || type == .video else { return nil }
        let raw = "site:www.bilibili.com/video/ \(trimmed)"
        let encoded = raw.addingPercentEncoding(withAllowedCharacters: .urlQueryAllowed) ?? raw
        return "https://www.bing.com/search?q=\(encoded)"
    }
}
