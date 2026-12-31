import Foundation

/// 上游 video/ui/components/RelatedVideoActionPolicy.kt 的 Swift 对照：相关推荐反馈原因（优化推荐/减少UP主/相似内容）、隐藏 BVID 过滤与标题关键词提取。
enum RecommendationFeedbackType: Equatable {
    case feedback, dislike
}

enum RecommendationFeedbackLocalAction: Equatable {
    case videoOnly, creator, similarContent
}

struct RecommendationFeedbackReason: Equatable {
    let name: String
    let toast: String
    let type: RecommendationFeedbackType
    let localAction: RecommendationFeedbackLocalAction
}

struct RelatedVideoActionSheetModel: Equatable {
    let feedbackReasons: [RecommendationFeedbackReason]
    let dislikeReasons: [RecommendationFeedbackReason]
}

func resolveRelatedVideoActionSheetModel(ownerName: String, ownerMid: Int64) -> RelatedVideoActionSheetModel {
    let trimmedOwner = ownerName.trimmingCharacters(in: .whitespacesAndNewlines)
    let ownerLabel: String
    if !trimmedOwner.isEmpty { ownerLabel = trimmedOwner }
    else if ownerMid > 0 { ownerLabel = "UP主\(ownerMid)" }
    else { ownerLabel = "UP主" }
    return RelatedVideoActionSheetModel(
        feedbackReasons: [
            RecommendationFeedbackReason(name: "恐怖血腥", toast: "将优化此类推荐", type: .feedback, localAction: .videoOnly),
            RecommendationFeedbackReason(name: "色情低俗", toast: "将优化此类推荐", type: .feedback, localAction: .videoOnly),
            RecommendationFeedbackReason(name: "封面恶心", toast: "将优化此类推荐", type: .feedback, localAction: .videoOnly),
            RecommendationFeedbackReason(name: "标题党/封面党", toast: "将优化此类推荐", type: .feedback, localAction: .videoOnly)
        ],
        dislikeReasons: [
            RecommendationFeedbackReason(name: "UP主：\(ownerLabel)", toast: "将减少该UP主的推荐", type: .dislike, localAction: .creator),
            RecommendationFeedbackReason(name: "和当前视频无关", toast: "将减少相似推荐", type: .dislike, localAction: .similarContent),
            RecommendationFeedbackReason(name: "不感兴趣", toast: "将减少此类推荐", type: .dislike, localAction: .videoOnly)
        ]
    )
}

func shouldRemoveRelatedVideoAfterFeedback(_ reason: RecommendationFeedbackReason) -> Bool {
    reason.type == .dislike
}

func resolveRelatedFeedbackToast(_ reason: RecommendationFeedbackReason) -> String {
    let trimmed = reason.toast.trimmingCharacters(in: .whitespacesAndNewlines)
    if !trimmed.isEmpty { return trimmed }
    return reason.type == .feedback ? "将优化此类推荐" : "将减少相似推荐"
}

func filterRelatedVideosByHiddenBvids(videos: [String], hiddenBvids: Set<String>) -> [String] {
    if hiddenBvids.isEmpty { return videos }
    let normalized = Set(hiddenBvids.map { $0.trimmingCharacters(in: .whitespacesAndNewlines) }.filter { !$0.isEmpty })
    if normalized.isEmpty { return videos }
    return videos.filter { !normalized.contains($0.trimmingCharacters(in: .whitespacesAndNewlines)) }
}

func extractRelatedFeedbackKeywords(title: String) -> Set<String> {
    let trimmedTitle = title.trimmingCharacters(in: .whitespacesAndNewlines)
    if trimmedTitle.isEmpty { return [] }
    let normalized = trimmedTitle.lowercased()
    let stopWords: Set<String> = ["视频", "合集", "最新", "一个", "我们", "你们", "今天", "真的", "这个"]
    var result: Set<String> = []
    if let zhRegex = try? NSRegularExpression(pattern: "[\\u4e00-\\u9fa5]{2,6}") {
        let ns = normalized as NSString
        let matches = zhRegex.matches(in: normalized, range: NSRange(location: 0, length: ns.length))
        var added = 0
        for match in matches {
            let token = ns.substring(with: match.range)
            if stopWords.contains(token) { continue }
            result.insert(token)
            added += 1
            if added >= 6 { break }
        }
    }
    if let enRegex = try? NSRegularExpression(pattern: "[a-z0-9]{3,}") {
        let ns = normalized as NSString
        let matches = enRegex.matches(in: normalized, range: NSRange(location: 0, length: ns.length))
        var added = 0
        for match in matches {
            result.insert(ns.substring(with: match.range))
            added += 1
            if added >= 4 { break }
        }
    }
    return result
}