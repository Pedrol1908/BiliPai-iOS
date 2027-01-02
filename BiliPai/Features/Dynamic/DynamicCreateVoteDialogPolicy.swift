import Foundation

/// 上游 dynamic/components/DynamicCreateVoteDialog.kt 的 Swift 对照：创建动态投票（问题与 2..10 选项校验、多选开关、时长档位、选项增删与提交禁用）。
let DYNAMIC_VOTE_MIN_OPTIONS = 2
let DYNAMIC_VOTE_MAX_OPTIONS = 10
let DYNAMIC_VOTE_DURATION_OPTIONS_MIN = [60, 1440, 4320, 10080]

struct DynamicCreateVoteDialogSpec: Equatable {
    var question: String
    var options: [String]
    var isMultiSelect: Bool
    var durationMinutes: Int
    var canAddOption: Bool
    var canSubmit: Bool
    var isSubmitting: Bool
    var validationMessage: String?
}

func resolveDynamicCreateVoteDialogSpec(question: String, options: [String], isMultiSelect: Bool, durationMinutes: Int, isSubmitting: Bool) -> DynamicCreateVoteDialogSpec {
    let trimmedQuestion = question.trimmingCharacters(in: .whitespacesAndNewlines)
    let cleaned = options.map { $0.trimmingCharacters(in: .whitespacesAndNewlines) }.filter { !$0.isEmpty }
    let message: String?
    if trimmedQuestion.isEmpty { message = "请输入投票问题" }
    else if cleaned.count < DYNAMIC_VOTE_MIN_OPTIONS { message = "至少填写 \(DYNAMIC_VOTE_MIN_OPTIONS) 个选项" }
    else { message = nil }
    return DynamicCreateVoteDialogSpec(question: trimmedQuestion, options: options, isMultiSelect: isMultiSelect, durationMinutes: max(durationMinutes, DYNAMIC_VOTE_DURATION_OPTIONS_MIN.first ?? 60), canAddOption: options.count < DYNAMIC_VOTE_MAX_OPTIONS && !isSubmitting, canSubmit: message == nil && cleaned.count <= DYNAMIC_VOTE_MAX_OPTIONS && !isSubmitting, isSubmitting: isSubmitting, validationMessage: message)
}

func resolveDynamicVoteDurationLabel(_ minutes: Int) -> String {
    if minutes >= 10080 { return "\(minutes / 10080) 周" }
    if minutes >= 1440 { return "\(minutes / 1440) 天" }
    if minutes >= 60 { return "\(minutes / 60) 小时" }
    return "\(max(minutes, 0)) 分钟"
}