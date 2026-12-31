import Foundation

/// 上游 PlaybackPowerPolicy.kt 的 Swift 对照：播放唤醒模式（无/本地/网络）。
enum PlaybackWakeMode: Equatable { case none, local, network }

enum PlaybackPowerPolicy {
    static func resolvePlaybackWakeMode(miniPlayerMode: MiniPlayerModeKind, stopPlaybackOnExit: Bool, forBackgroundAudio: Bool = false) -> PlaybackWakeMode {
        if stopPlaybackOnExit { return .none }
        if forBackgroundAudio { return .network }
        switch miniPlayerMode {
        case .systemPip, .inAppAndSystemPip: return .network
        case .off, .inAppOnly: return .local
        }
    }
}