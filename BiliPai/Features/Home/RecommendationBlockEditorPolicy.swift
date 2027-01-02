import Foundation

/// 上游 home/RecommendationBlockEditor.kt 的 Swift 对照：推荐屏蔽编辑器（标题/UP 预填清洗、按行去空配词集合、撤销反馈与保存失败提示）。
enum RecommendationBlockFieldSpec: String, Equatable, CaseIterable { case title = "TITLE", upName = "UP_NAME" }

func recommendationBlockActionLabel(_ field: RecommendationBlockFieldSpec) -> String {
    field == .title ? "屏蔽标题" : "屏蔽 UP 主"
}

func prefillRecommendationBlockField(_ field: RecommendationBlockFieldSpec, videoTitle: String, ownerName: String) -> String {
    let raw = field == .title ? videoTitle : ownerName
    return raw.trimmingCharacters(in: .whitespacesAndNewlines).replacingOccurrences(of: "\r", with: " ").replacingOccurrences(of: "\n", with: " ")
}

func recommendationBlockTerms(from text: String) -> Set<String> {
    var result = Set<String>()
    for line in text.split(separator: "\n", omittingEmptySubsequences: false) {
        let trimmed = line.trimmingCharacters(in: .whitespacesAndNewlines)
        if !trimmed.isEmpty { result.insert(trimmed) }
    }
    return result
}

func resolveRecommendationBlockUndoFeedback(saved: Bool) -> String { saved ? "已撤销屏蔽" : "保存失败" }

func canSaveRecommendationBlockText(_ text: String) -> Bool { !recommendationBlockTerms(from: text).isEmpty }