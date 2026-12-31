import Foundation

/// 上游 FullscreenKeyboardPolicy.kt 的 Swift 对照：全屏播放器键盘快捷键动作解析。
enum FullscreenShortcutKey: Equatable { case space, left, right, escape, keyF, keyM, keyD, keyL, other }
enum FullscreenKeyboardAction: Equatable { case playPause, seekBackward, seekForward, closeTopLayer, toggleFullscreen, toggleMute, toggleDanmaku, toggleLock, none }

enum FullscreenKeyboardPolicy {
    static func resolveFullscreenKeyboardAction(key: FullscreenShortcutKey, isKeyDown: Bool, hasCommandModifier: Bool, shortcutsEnabled: Bool) -> FullscreenKeyboardAction {
        if !isKeyDown || hasCommandModifier || !shortcutsEnabled { return .none }
        switch key {
        case .space: return .playPause
        case .left: return .seekBackward
        case .right: return .seekForward
        case .escape: return .closeTopLayer
        case .keyF: return .toggleFullscreen
        case .keyM: return .toggleMute
        case .keyD: return .toggleDanmaku
        case .keyL: return .toggleLock
        case .other: return .none
        }
    }
}