import Foundation

/// 上游 VideoCardHistoryProgressPolicy.kt 的 Swift 对照：首页卡片历史进度状态/进度条显示与比例。
enum VideoCardHistoryProgressPolicy {
    static func resolveVideoCardHistoryProgressState(viewAt: Int64, durationSec: Int, progressSec: Int, localPositionMs: Int64 = 0) -> VideoProgressDisplayState {
        resolveVideoDisplayProgressState(serverProgressSec: progressSec, durationSec: durationSec, localPositionMs: localPositionMs, viewAt: viewAt)
    }

    static func shouldShowVideoCardHistoryProgressBar(viewAt: Int64, durationSec: Int, progressSec: Int, localPositionMs: Int64 = 0) -> Bool {
        resolveVideoCardHistoryProgressState(viewAt: viewAt, durationSec: durationSec, progressSec: progressSec, localPositionMs: localPositionMs).showProgressBar
    }

    static func resolveVideoCardHistoryProgressFraction(progressSec: Int, durationSec: Int) -> Float {
        resolveVideoCardHistoryProgressState(viewAt: 1, durationSec: durationSec, progressSec: progressSec).progressFraction
    }

    static func resolveVideoCardHistoryProgressBarColor(themePrimary: Int) -> Int { themePrimary }
}