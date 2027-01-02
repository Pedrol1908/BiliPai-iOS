import Foundation

/// 上游 video/danmaku/CommandDanmakuPolicy.kt 的 Swift 对照：指令弹幕策略（类型 UP/LINK/ATTENTION/TEXT/VOTE；投票种类 UNKNOWN/VOTE/GRADE；打分星级固定 [2,4,6,8,10] 且重复分保留首个原选项；显示窗口 start<=pos<start+dur；普通指令默认时长 3000ms、旧版高级指令 5000ms、投票/打分兜底 8000ms；不可见指令 UPOWER_STATE/UPGRADE_STATE/PANEL_STATE 直接忽略；投票指令名 #VOTE#/VIDEO_VOTE_MSG，打分指令名 #GRADE#/GRADE_MSG/VIDEO_GRADE_MSG；文本字段候选 text/content/msg/message/title；ATTENTION 与 VOTE 不降级为高级弹幕文本；旧版高级弹幕数据 startX 0.5/startY 0.1/fontSize 20/color 0xFFD700/alpha 0.9；默认文案「互动投票」「打分」「关注 UP」「UP 主提示」；attention extra 的 duration>0 覆盖默认、icon/aid/bvid/title/posX/posY/type 解析与 posX_2/posY_2 除以 100 后钳 0..1；投票 id 依次 grade_id/id（打分优先 grade_id）与 vote_id/id/grade_id，标题 msg/title/question，打分无选项时生成 2/4/6/8/10 默认项，my_vote>0 作为选中项）。
enum CommandDanmakuTypeSpec: String {
    case up = "UP"
    case link = "LINK"
    case attention = "ATTENTION"
    case text = "TEXT"
    case vote = "VOTE"
}

enum VoteDanmakuKindSpec: String {
    case unknown = "UNKNOWN"
    case vote = "VOTE"
    case grade = "GRADE"
}

let COMMAND_DANMAKU_GRADE_SCORES: [Int] = [2, 4, 6, 8, 10]
let COMMAND_DANMAKU_DURATION_MS: Int64 = 3000
let COMMAND_DANMAKU_VOTE_DURATION_MS: Int64 = 8000
let COMMAND_DANMAKU_LEGACY_ADVANCED_DURATION_MS: Int64 = 5000
let COMMAND_DANMAKU_NON_VISUAL_TYPES: [String] = ["UPOWER_STATE", "UPGRADE_STATE", "PANEL_STATE"]
let COMMAND_DANMAKU_VOTE_NAMES: [String] = ["#VOTE#", "VIDEO_VOTE_MSG"]
let COMMAND_DANMAKU_GRADE_NAMES: [String] = ["#GRADE#", "GRADE_MSG", "VIDEO_GRADE_MSG"]
let COMMAND_DANMAKU_TEXT_FIELDS: [String] = ["text", "content", "msg", "message", "title"]
let COMMAND_DANMAKU_LEGACY_START_X: Float = 0.5
let COMMAND_DANMAKU_LEGACY_START_Y: Float = 0.1
let COMMAND_DANMAKU_LEGACY_FONT_SIZE: Float = 20
let COMMAND_DANMAKU_LEGACY_COLOR: UInt32 = 0xFFD700
let COMMAND_DANMAKU_LEGACY_ALPHA: Float = 0.9
let COMMAND_DANMAKU_TEXT_VOTE = "互动投票"
let COMMAND_DANMAKU_TEXT_GRADE = "打分"
let COMMAND_DANMAKU_TEXT_ATTENTION = "关注 UP"
let COMMAND_DANMAKU_TEXT_UP_TIP = "UP 主提示"

struct CommandVoteOptionSpec: Equatable {
    let id: String
    let label: String
    let score: Int?
    let optionIndex: Int?
}

func isCommandDanmakuActiveSpec(startTimeMs: Int64, durationMs: Int64, positionMs: Int64) -> Bool {
    positionMs >= startTimeMs && positionMs - startTimeMs < durationMs
}

func resolveCommandDanmakuTypeSpec(commandType: String, voteKind: VoteDanmakuKindSpec) -> CommandDanmakuTypeSpec {
    let normalized = commandType.trimmingCharacters(in: .whitespaces).uppercased()
    if voteKind != .unknown { return .vote }
    switch normalized {
    case "#UP#": return .up
    case "#LINK#": return .link
    case "#ATTENTION#": return .attention
    default: return .text
    }
}

func resolveVoteKindSpec(commandType: String) -> VoteDanmakuKindSpec {
    let normalized = commandType.trimmingCharacters(in: .whitespaces).uppercased()
    if COMMAND_DANMAKU_VOTE_NAMES.contains(normalized) { return .vote }
    if COMMAND_DANMAKU_GRADE_NAMES.contains(normalized) { return .grade }
    return .unknown
}

func isCommandDanmakuNonVisualSpec(commandType: String) -> Bool {
    COMMAND_DANMAKU_NON_VISUAL_TYPES.contains(commandType.trimmingCharacters(in: .whitespaces).uppercased())
}

func resolveGradeStarOptionsSpec(options: [CommandVoteOptionSpec]) -> [CommandVoteOptionSpec?] {
    var firstByScore: [Int: CommandVoteOptionSpec] = [:]
    for option in options {
        guard let score = option.score, COMMAND_DANMAKU_GRADE_SCORES.contains(score), firstByScore[score] == nil else { continue }
        firstByScore[score] = option
    }
    return COMMAND_DANMAKU_GRADE_SCORES.map { firstByScore[$0] }
}

func resolveCommandDanmakuFallbackDurationSpec(hasExplicitDuration: Bool, explicitDurationMs: Int64, voteKind: VoteDanmakuKindSpec) -> Int64 {
    if hasExplicitDuration && explicitDurationMs > 0 { return explicitDurationMs }
    return voteKind == .unknown ? COMMAND_DANMAKU_DURATION_MS : COMMAND_DANMAKU_VOTE_DURATION_MS
}

func shouldDowngradeCommandToLegacyAdvancedSpec(type: CommandDanmakuTypeSpec) -> Bool {
    type != .attention && type != .vote
}

func resolveCommandDanmakuFallbackTextSpec(type: CommandDanmakuTypeSpec, voteKind: VoteDanmakuKindSpec) -> String? {
    switch type {
    case .attention: return COMMAND_DANMAKU_TEXT_ATTENTION
    case .up: return COMMAND_DANMAKU_TEXT_UP_TIP
    case .text: return nil
    case .vote: return voteKind == .grade ? COMMAND_DANMAKU_TEXT_GRADE : COMMAND_DANMAKU_TEXT_VOTE
    case .link: return nil
    }
}

func resolveCommandPositionRatioSpec(rawPercent: Float?) -> Float? {
    guard let raw = rawPercent, raw.isFinite else { return nil }
    return min(max(raw / 100, 0), 1)
}

func resolveGradeDefaultOptionsSpec() -> [CommandVoteOptionSpec] {
    COMMAND_DANMAKU_GRADE_SCORES.map { CommandVoteOptionSpec(id: String($0), label: String($0), score: $0, optionIndex: nil) }
}

func resolveGradeVoteIdSpec(gradeId: String, id: String) -> String {
    let g = gradeId.trimmingCharacters(in: .whitespaces)
    return g.isEmpty ? id : gradeId
}

func resolveVoteIdSpec(voteId: String, id: String, gradeId: String) -> String {
    if !voteId.trimmingCharacters(in: .whitespaces).isEmpty { return voteId }
    if !id.trimmingCharacters(in: .whitespaces).isEmpty { return id }
    return gradeId
}

func resolveVoteTitleSpec(kind: VoteDanmakuKindSpec, msg: String, title: String, question: String) -> String {
    if kind == .grade && !msg.trimmingCharacters(in: .whitespaces).isEmpty { return msg }
    if !title.trimmingCharacters(in: .whitespaces).isEmpty { return title }
    return question
}

func resolveVoteSelectedIndexSpec(kind: VoteDanmakuKindSpec, myVote: Int) -> Int? {
    kind == .grade ? nil : (myVote > 0 ? myVote : nil)
}

func filterVisibleCommandDanmakuItemsSpec(itemCount: Int, hideInteractiveCommands: Bool) -> Int {
    hideInteractiveCommands ? 0 : itemCount
}

func resolveCommandDanmakuItemIdSpec(cmdId: String) -> String {
    "cmd_\(cmdId)"
}

func resolveCommandLegacyAdvancedStartXSpec() -> Float {
    COMMAND_DANMAKU_LEGACY_START_X
}

func resolveCommandLegacyAdvancedFontSizeSpec() -> Float {
    COMMAND_DANMAKU_LEGACY_FONT_SIZE
}