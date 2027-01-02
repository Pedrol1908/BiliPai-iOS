import Foundation

/// 上游 home/components/cards/VideoCardShellReturnChrome.kt 的 Swift 对照：源卡信息区返回 chrome（仅 chrome 透明度不整卡透明；快速返回跳过；横卡才随主进度移动；绘制阶段读取所有权）。
struct VideoCardShellReturnChromeSpec: Equatable {
    var enabled: Bool
    var chromeAlpha: Float
    var appliesWholeCardAlpha: Bool = false
    var followsShellMotion: Bool
    var horizontalMoveDp: Float
    var resolvesOwnershipAtDraw: Bool
    var bvid: String
}

func resolveVideoCardShellReturnChromeSpec(enabled: Bool, bvid: String, isReturningFromDetail: Bool, isQuickReturn: Bool, followShellMotion: Bool, progress: Float, resolveOwnershipAtDraw: Bool) -> VideoCardShellReturnChromeSpec {
    let active = enabled && !bvid.isEmpty && isReturningFromDetail && !isQuickReturn
    let p = min(max(progress, 0), 1)
    return VideoCardShellReturnChromeSpec(enabled: active, chromeAlpha: active ? 1 - p : 0, followsShellMotion: active && followShellMotion, horizontalMoveDp: active && followShellMotion ? -12 * p : 0, resolvesOwnershipAtDraw: resolveOwnershipAtDraw, bvid: bvid)
}

func shouldApplyWholeCardAlphaDuringReturn() -> Bool { false }
func shouldSkipReturnChromeForQuickReturn(isQuickReturn: Bool) -> Bool { isQuickReturn }