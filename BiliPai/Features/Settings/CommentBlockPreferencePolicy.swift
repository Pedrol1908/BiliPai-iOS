import Foundation

/// 上游 settings/CommentBlockPreference.kt 的 Swift 对照：评论屏蔽偏好（等级 0/关闭到上限、@ 提及模式、规则类型、保存确认与状态提示）。
let COMMENT_BLOCK_LEVEL_MIN = 1
let COMMENT_BLOCK_LEVEL_MAX = 10
let COMMENT_BLOCK_LEVEL_OFF = 0

struct CommentBlockPreferenceSpec: Equatable {
    var level: Int
    var mentionMode: String
    var ruleType: String
    var isEnabled: Bool
    var showsConfirmDialog: Bool
    var pendingSave: Bool
}

func resolveCommentBlockPreferenceSpec(level: Int, mentionMode: String, ruleType: String, ruleCount: Int) -> CommentBlockPreferenceSpec {
    let clamped = level <= 0 ? COMMENT_BLOCK_LEVEL_OFF : min(max(level, COMMENT_BLOCK_LEVEL_MIN), COMMENT_BLOCK_LEVEL_MAX)
    return CommentBlockPreferenceSpec(level: clamped, mentionMode: mentionMode, ruleType: ruleType, isEnabled: clamped > 0 || ruleCount > 0, showsConfirmDialog: false, pendingSave: false)
}

func resolveCommentBlockLevelIncrease(current: Int, delta: Int = 1) -> Int {
    min(max(current + delta, COMMENT_BLOCK_LEVEL_OFF), COMMENT_BLOCK_LEVEL_MAX)
}

func resolveCommentBlockLevelDecrease(current: Int, delta: Int = 1) -> Int {
    min(max(current - delta, COMMENT_BLOCK_LEVEL_OFF), COMMENT_BLOCK_LEVEL_MAX)
}

func shouldShowCommentBlockClearConfirm(ruleCount: Int, level: Int) -> Bool { ruleCount > 0 || level > COMMENT_BLOCK_LEVEL_OFF }