import Foundation

/// 上游 live/components/LiveMatchBracket.kt 的 Swift 对照：赛事对阵图（节点 208x184、列距 240、行距 200、连线 1.5dp alpha 0.5、截断提示、比分仅 status∈2..3 或已有胜者时显示、胜者加粗、空队名「待定」、负分显示破折号、contestId>0 才显示评分按钮）。
let LIVE_MATCH_BRACKET_NODE_WIDTH_DP: Float = 208
let LIVE_MATCH_BRACKET_NODE_HEIGHT_DP: Float = 184
let LIVE_MATCH_BRACKET_COLUMN_PITCH_DP: Float = 240
let LIVE_MATCH_BRACKET_ROW_PITCH_DP: Float = 200
let LIVE_MATCH_BRACKET_LINE_ALPHA: Float = 0.5
let LIVE_MATCH_BRACKET_LINE_STROKE_DP: Float = 1.5
let LIVE_MATCH_BRACKET_NODE_PADDING_DP: Float = 12
let LIVE_MATCH_BRACKET_CONTENT_SPACING_DP: Float = 8
let LIVE_MATCH_BRACKET_TBD_LABEL = "待定"

struct LiveMatchBracketCanvasSpec: Equatable {
    let width: Float
    let height: Float
}

struct LiveMatchBracketTeamDisplaySpec: Equatable {
    let displayName: String
    let scoreText: String
    let isWinnerBold: Bool
}

func resolveLiveMatchBracketCanvasSpec(columns: Int, rows: Int) -> LiveMatchBracketCanvasSpec {
    let width = LIVE_MATCH_BRACKET_COLUMN_PITCH_DP * Float(max(columns - 1, 0)) + LIVE_MATCH_BRACKET_NODE_WIDTH_DP
    let height = LIVE_MATCH_BRACKET_ROW_PITCH_DP * Float(max(rows - 1, 0)) + LIVE_MATCH_BRACKET_NODE_HEIGHT_DP
    return LiveMatchBracketCanvasSpec(width: width, height: height)
}

func resolveLiveMatchBracketScoresKnownSpec(contestStatus: Int?, winnerId: Int64) -> Bool {
    if let status = contestStatus, status == 2 || status == 3 { return true }
    return winnerId > 0
}

func resolveLiveMatchBracketTeamDisplaySpec(name: String, score: Int?, scoresKnown: Bool, isWinner: Bool) -> LiveMatchBracketTeamDisplaySpec {
    let displayName = name.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty ? LIVE_MATCH_BRACKET_TBD_LABEL : name
    let shownScore: Int? = scoresKnown ? score : nil
    let scoreText: String
    if let value = shownScore, value >= 0 { scoreText = String(value) } else { scoreText = "—" }
    return LiveMatchBracketTeamDisplaySpec(displayName: displayName, scoreText: scoreText, isWinnerBold: isWinner)
}

func shouldShowLiveMatchBracketGradeButtonSpec(contestId: Int64) -> Bool {
    contestId > 0
}

func shouldShowLiveMatchBracketSpec(nodeCount: Int) -> Bool {
    nodeCount > 0
}