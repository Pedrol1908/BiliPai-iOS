import Foundation

/// 上游 video/ui/components/CommentAvatarPush.kt 的 Swift 对照：评论头像上推（上推头像可进入下一条顶部内边距衔接；该边界保持透明防止后续项盖住；关闭时行保持完整背景）。
struct CommentAvatarPushSpec: Equatable {
    var enabledForAvatarPushMode: Bool
    var pushedOffsetYPx: Float
    var gutterTransparent: Bool
    var clipsToRowBounds: Bool
    var sourceSettingEnabled: Bool
}

func resolveCommentAvatarPushSpec(sourceSettingEnabled: Bool, rowIndex: Int, pushDistancePx: Float, isPushedMode: Bool) -> CommentAvatarPushSpec {
    let enabled = sourceSettingEnabled && isPushedMode && rowIndex > 0
    let offset = enabled ? min(max(pushDistancePx, 0), 24) : 0
    return CommentAvatarPushSpec(enabledForAvatarPushMode: enabled, pushedOffsetYPx: offset, gutterTransparent: enabled, clipsToRowBounds: !enabled, sourceSettingEnabled: sourceSettingEnabled)
}

func shouldKeepCommentRowBackgroundFullWhenAvatarPushDisabled(pushModeEnabled: Bool) -> Bool { !pushModeEnabled }