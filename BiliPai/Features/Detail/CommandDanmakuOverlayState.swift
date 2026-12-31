import Foundation

/// 上游 video/ui/overlay/CommandDanmakuOverlayState.kt 的 Swift 对照：互动弹幕（投票/评分）会话级已关闭、选择、提交中与评分汇总状态。
enum CommandDanmakuType: Equatable {
    case vote, grade, other
}

enum CommandVoteDanmakuKind: Equatable {
    case grade, vote, none
}

struct CommandGradeSummary: Equatable {
    let userScore: Int?

    func normalized() -> CommandGradeSummary {
        guard let userScore else { return CommandGradeSummary(userScore: nil) }
        return CommandGradeSummary(userScore: min(max(userScore, 0), 10))
    }
}

struct CommandVoteOption: Equatable {
    let score: Int
    let label: String

    init(score: Int, label: String = "") {
        self.score = score
        self.label = label
    }
}

let GRADE_STAR_SCORES: Set<Int> = [1, 2, 3, 4, 5]

struct CommandDanmakuItem: Equatable {
    let id: String
    let type: CommandDanmakuType
    let voteKind: CommandVoteDanmakuKind
    let gradeSummary: CommandGradeSummary?
    let voteSelectedIndex: Int?

    init(id: String, type: CommandDanmakuType = .other, voteKind: CommandVoteDanmakuKind = .none, gradeSummary: CommandGradeSummary? = nil, voteSelectedIndex: Int? = nil) {
        self.id = id
        self.type = type
        self.voteKind = voteKind
        self.gradeSummary = gradeSummary
        self.voteSelectedIndex = voteSelectedIndex
    }
}

final class CommandDanmakuOverlayState {
    private var dismissed: [String: Bool] = [:]
    private var selections: [String: CommandVoteOption] = [:]
    private var submissions: [String: Bool] = [:]
    private var gradeSummaries: [String: CommandGradeSummary] = [:]

    func isDismissed(id: String) -> Bool { dismissed[id] == true }
    func selection(id: String) -> CommandVoteOption? { selections[id] }
    func dismiss(id: String) { dismissed[id] = true }

    func gradeSummary(item: CommandDanmakuItem) -> CommandGradeSummary? {
        gradeSummaries[item.id] ?? item.gradeSummary?.normalized()
    }

    func gradeScore(item: CommandDanmakuItem) -> Int? {
        selections[item.id]?.score ?? gradeSummary(item: item)?.userScore
    }

    func isSubmitting(id: String) -> Bool { submissions[id] == true }

    func beginGradeSubmission(item: CommandDanmakuItem, option: CommandVoteOption) -> Bool {
        if item.voteKind != .grade || !GRADE_STAR_SCORES.contains(option.score) || isDismissed(id: item.id) || isSubmitting(id: item.id) || gradeScore(item: item) != nil {
            return false
        }
        submissions[item.id] = true
        return true
    }

    func completeGradeSubmission(item: CommandDanmakuItem, option: CommandVoteOption) {
        if !isSubmitting(id: item.id) { return }
        selections[item.id] = option
        gradeSummaries[item.id] = CommandGradeSummary(userScore: option.score).normalized()
        submissions.removeValue(forKey: item.id)
    }

    func beginVoteSubmission(item: CommandDanmakuItem) -> Bool {
        if item.type != .vote || item.voteKind == .grade || isDismissed(id: item.id) || isSubmitting(id: item.id) || selection(id: item.id) != nil || item.voteSelectedIndex != nil {
            return false
        }
        submissions[item.id] = true
        return true
    }

    func completeVoteSubmission(item: CommandDanmakuItem, option: CommandVoteOption) {
        if !isSubmitting(id: item.id) { return }
        selections[item.id] = option
        submissions.removeValue(forKey: item.id)
    }

    func endSubmission(id: String) { submissions.removeValue(forKey: id) }

    func updateGradeSummary(id: String, summary: CommandGradeSummary) {
        gradeSummaries[id] = summary.normalized()
    }
}