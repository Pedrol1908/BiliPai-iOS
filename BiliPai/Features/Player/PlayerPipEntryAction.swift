import Foundation

/// 上游 PlayerPipEntryAction.kt 的 Swift 对照：画中画入口动作选择。
enum PlayerPipEntryAction: Equatable { case systemPip, inAppMini }
enum MiniPlayerModeKind: Equatable {
    case systemPip, inAppOnly, off, inAppAndSystemPip
    var supportsSystemPip: Bool { self == .systemPip || self == .inAppAndSystemPip }
}

enum PlayerPipEntryActionResolver {
    static func resolve(mode: MiniPlayerModeKind, systemPipSupported: Bool, stopPlaybackOnExit: Bool = false, backgroundPlaybackEnabled: Bool = true) -> PlayerPipEntryAction {
        if !stopPlaybackOnExit && backgroundPlaybackEnabled && systemPipSupported && mode.supportsSystemPip { return .systemPip }
        return .inAppMini
    }
}