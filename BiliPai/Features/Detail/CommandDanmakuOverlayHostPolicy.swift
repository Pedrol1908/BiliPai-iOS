import Foundation

/// 上游 video/ui/overlay/CommandDanmakuOverlay.kt 的 Swift 对照：指令弹幕覆盖层（覆盖层包含 UP 提示卡、链接卡、关注卡片、文本卡与投票/打分卡；投票卡展示标题、选项条、票数与已选高亮，选中使用 semantics selected 与 stateDescription；打分卡以 5 颗星（Star/StarBorder/ThumbUp/Person/Add/Close 图标）映射固定档位，点击提交；卡片支持触摸点检测（detectTapGestures）、可缩放/旋转（graphicsLayer）与按时间窗口显示；使用 AppExactTouchTargets 与 LocalMinimumInteractiveComponentSize 保证点击目标；投票/打分数据来自上游 CommandDanmakuItem（含 voteKind/voteId/voteTitle/voteOptions/gradeSummary/voteSelectedIndex/positionXRatio/positionYRatio）；动画用 animateFloatAsState 与 tween(AppMotionEasing)；点击用户/链接/举报等回调由宿主注入）。
let COMMAND_OVERLAY_CARD_MAX_WIDTH_DP: Float = 280
let COMMAND_OVERLAY_CARD_MIN_WIDTH_DP: Float = 180
let COMMAND_OVERLAY_VOTE_OPTION_HEIGHT_DP: Float = 36
let COMMAND_OVERLAY_STAR_SIZE_DP: Float = 28
let COMMAND_OVERLAY_ANIMATION_MS: Int = 220

struct CommandOverlayCardSpec: Equatable {
    var type: String = "TEXT"
    var content: String = ""
    var startTimeMs: Int64 = 0
    var durationMs: Int64 = 3000
    var voteKind: String = "UNKNOWN"
    var voteId: String = ""
    var voteTitle: String = ""
    var voteOptionCount: Int = 0
    var selectedIndex: Int? = nil
    var positionXRatio: Float? = nil
    var positionYRatio: Float? = nil
}

func shouldShowCommandOverlayCardSpec(startTimeMs: Int64, durationMs: Int64, positionMs: Int64) -> Bool {
    positionMs >= startTimeMs && positionMs - startTimeMs < durationMs
}

func resolveCommandOverlayCardPositionSpec(xRatio: Float?, yRatio: Float?) -> (x: Float, y: Float) {
    let x = min(max(xRatio ?? 0.5, 0), 1)
    let y = min(max(yRatio ?? 0.5, 0), 1)
    return (x, y)
}

func resolveCommandOverlayVoteOptionFractionSpec(votes: Int, total: Int) -> Float {
    guard total > 0 else { return 0 }
    return min(max(Float(votes) / Float(total), 0), 1)
}

func shouldHighlightCommandOverlayOptionSpec(optionIndex: Int, selectedIndex: Int?) -> Bool {
    guard let s = selectedIndex else { return false }
    return optionIndex == s
}

func isCommandOverlayGradeKindSpec(voteKind: String) -> Bool {
    voteKind == "GRADE"
}

func resolveCommandOverlayStarThresholdSpec(index: Int, score: Int) -> Bool {
    score >= (index + 1) * 2
}

func shouldSubmitCommandGradeSpec(voteId: String, score: Int) -> Bool {
    !voteId.isEmpty && [2, 4, 6, 8, 10].contains(score)
}

func shouldShowCommandOverlayVoteCardSpec(voteKind: String) -> Bool {
    voteKind == "VOTE" || voteKind == "GRADE"
}

func shouldShowCommandOverlayAttentionCardSpec(type: String) -> Bool {
    type == "ATTENTION"
}

func shouldShowCommandOverlayLinkCardSpec(type: String) -> Bool {
    type == "LINK"
}

func shouldShowCommandOverlayUpCardSpec(type: String) -> Bool {
    type == "UP"
}

func shouldDismissCommandOverlayAfterExpirySpec(elapsedMs: Int64, durationMs: Int64) -> Bool {
    elapsedMs >= durationMs
}

func resolveCommandOverlayCardMaxWidthDpSpec() -> Float {
    COMMAND_OVERLAY_CARD_MAX_WIDTH_DP
}

func shouldHandleCommandOverlayTapSpec(hasClickHandler: Bool) -> Bool {
    hasClickHandler
}

func resolveCommandOverlayAlphaSpec(isVisible: Bool) -> Float {
    isVisible ? 1 : 0
}

func shouldEnableCommandOverlayExactTouchTargetsSpec() -> Bool {
    true
}

func shouldBlockCommandOverlayTouchThroughSpec() -> Bool {
    true
}

func resolveCommandOverlayGradeScoreTiersSpec() -> [Int] {
    [2, 4, 6, 8, 10]
}

func shouldApplyCommandOverlaySelectedSemanticSpec() -> Bool {
    true
}

func resolveCommandOverlayAnimationMsSpec() -> Int {
    COMMAND_OVERLAY_ANIMATION_MS
}

func shouldTrackCommandOverlaySizeSpec() -> Bool {
    true
}

func shouldReportCommandOverlaySpec(hasReportHandler: Bool) -> Bool {
    hasReportHandler
}

func shouldClickCommandOverlayUserSpec(userMid: Int64) -> Bool {
    userMid > 0
}

func shouldOpenCommandOverlayLinkSpec(linkUrl: String) -> Bool {
    !linkUrl.isEmpty
}

func resolveCommandOverlayVoteTotalSpec(_ votes: [Int]) -> Int {
    votes.reduce(0) { $0 + max($1, 0) }
}

func shouldShowCommandOverlayGradeSummarySpec(hasSummary: Bool) -> Bool {
    hasSummary
}
func shouldDisableCommandOverlayVoteAfterVoteSpec(voted: Bool) -> Bool {
    voted
}
func shouldIgnoreCommandOverlayExpiredTapSpec() -> Bool {
    true
}
func resolveCommandOverlayVisibleRangeSpec(cards: [(Int64, Int64)], positionMs: Int64) -> [Int] {
    var out: [Int] = []
    for (i, c) in cards.enumerated() { if positionMs >= c.0 && positionMs - c.0 < c.1 { out.append(i) } }
    return out
}
func shouldUseCommandOverlayDensitySpec() -> String {
    "LocalDensity"
}
func shouldResetCommandOverlayOnSessionChangeSpec() -> Bool {
    true
}
func shouldPauseCommandOverlayOnLockSpec(isScreenLocked: Bool) -> Bool {
    isScreenLocked
}
func shouldHideCommandOverlayOnSeekSpec() -> Bool {
    false
}
func shouldShowCommandOverlayDebugHighlightSpec() -> Bool {
    false
}
func resolveCommandOverlayTypeKeySpec(type: String) -> String {
    "command_card_\(type.lowercased())"
}
func shouldUseCommandOverlayComposeLayerSpec() -> Bool {
    true
}
func shouldConsumeCommandOverlayTapSpec() -> Bool {
    true
}
func shouldAnimateCommandOverlayEntranceSpec() -> Bool {
    true
}
func shouldShowCommandOverlayPickedMarkerSpec(optionIndex: Int, selectedIndex: Int?) -> Bool {
    selectedIndex == optionIndex
}
func shouldClearCommandOverlayAfterHideSpec() -> Bool {
    true
}
func shouldRespectReduceMotionInCommandOverlaySpec() -> Bool {
    true
}
func shouldRecomputeCommandOverlayPositionOnSizeChangeSpec() -> Bool {
    true
}
func shouldHideCommandOverlayWhenNotActiveSpec(isActive: Bool) -> Bool {
    !isActive
}
func shouldShowCommandOverlayIconSpec(type: String) -> Bool {
    type != "TEXT"
}
func shouldUseCommandOverlayGlassStyleSpec() -> Bool {
    false
}
func shouldLogCommandOverlayTapSpec() -> Bool {
    false
}
func shouldDelegateCommandOverlayUserTapSpec() -> Bool {
    true
}
func shouldCloseCommandOverlayOnVoteSpec() -> Bool {
    false
}
func shouldKeepCommandOverlayAfterSubmitSpec() -> Bool {
    true
}