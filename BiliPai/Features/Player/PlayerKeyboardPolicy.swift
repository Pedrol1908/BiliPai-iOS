import Foundation

/// 上游 video/player/PlayerKeyboardPolicy.kt 的 Swift 对照：播放器快捷键动作、重复规则、方向键步长、百分比定位与焦点稳定流程。
enum PlayerKeyAction: Equatable {
    case playPause
    case seekRelative(deltaMs: Int64)
    case seekPercent(fraction: Float)
    case volumeUp, volumeDown, toggleMute
    case toggleTheaterMode, toggleFullscreen, toggleDanmaku
    case toggleLike, coin, toggleFavorite, tripleAction
    case takeScreenshot, toggleScreenLock, previousPart, nextPart
    case setSpeed(speed: Float)
}

let KEYBOARD_SEEK_SHORT_STEP_MS: Int64 = 5_000
let KEYBOARD_SEEK_LONG_STEP_MS: Int64 = 10_000
let PLAYER_KEYBOARD_FOCUS_STABLE_HOLD_MS: Int64 = 350
let PLAYER_KEYBOARD_FOCUS_MAX_SETTLE_MS: Int64 = 1_500
let PLAYER_KEYBOARD_FOCUS_RETRY_INTERVAL_MS: Int64 = 80
let PLAYER_KEYBOARD_FOCUS_MAX_ATTEMPTS = 12

func allowsPlayerKeyRepeat(_ action: PlayerKeyAction) -> Bool {
    switch action {
    case .seekRelative, .volumeUp, .volumeDown: return true
    default: return false
    }
}

/// 纯按键枚举版本（Swift 侧以字符/键名表示物理键）：返回 nil 表示不消费。
func resolvePlayerKeyAction(key: String, shift: Bool = false, isRepeat: Bool = false, isScreenLocked: Bool = false, isInPipMode: Bool = false, isTextInputActive: Bool = false, lockKey: String = "l", customizedKeys: Set<String> = []) -> PlayerKeyAction? {
    if isInPipMode || isTextInputActive { return nil }
    if isScreenLocked {
        return (!isRepeat && key == lockKey) ? .toggleScreenLock : nil
    }
    func accept(_ action: PlayerKeyAction) -> PlayerKeyAction? {
        (!isRepeat || allowsPlayerKeyRepeat(action)) ? action : nil
    }
    let normalized = key.lowercased()
    if shift {
        switch normalized {
        case "arrowleft": return accept(.seekRelative(deltaMs: -KEYBOARD_SEEK_LONG_STEP_MS))
        case "arrowright": return accept(.seekRelative(deltaMs: KEYBOARD_SEEK_LONG_STEP_MS))
        case "1", "numpad1": return accept(.setSpeed(speed: 1.0))
        case "2", "numpad2": return accept(.setSpeed(speed: 2.0))
        default: return nil
        }
    }
    if !customizedKeys.contains("playPause") && normalized == "k" { return accept(.playPause) }
    if !customizedKeys.contains("fullscreen") && (normalized == "enter" || normalized == "numpadenter") { return accept(.toggleFullscreen) }
    switch normalized {
    case "arrowleft": return accept(.seekRelative(deltaMs: -KEYBOARD_SEEK_SHORT_STEP_MS))
    case "arrowright": return accept(.seekRelative(deltaMs: KEYBOARD_SEEK_SHORT_STEP_MS))
    case "j": return accept(.seekRelative(deltaMs: -KEYBOARD_SEEK_LONG_STEP_MS))
    case "arrowup": return accept(.volumeUp)
    case "arrowdown": return accept(.volumeDown)
    case "0", "numpad0": return accept(.seekPercent(fraction: 0.0))
    case "1", "numpad1": return accept(.seekPercent(fraction: 0.1))
    case "2", "numpad2": return accept(.seekPercent(fraction: 0.2))
    case "3", "numpad3": return accept(.seekPercent(fraction: 0.3))
    case "4", "numpad4": return accept(.seekPercent(fraction: 0.4))
    case "5", "numpad5": return accept(.seekPercent(fraction: 0.5))
    case "6", "numpad6": return accept(.seekPercent(fraction: 0.6))
    case "7", "numpad7": return accept(.seekPercent(fraction: 0.7))
    case "8", "numpad8": return accept(.seekPercent(fraction: 0.8))
    case "9", "numpad9": return accept(.seekPercent(fraction: 0.9))
    default: return nil
    }
}

func calculateSeekTargetPositionMs(currentPositionMs: Int64, durationMs: Int64, action: PlayerKeyAction) -> Int64? {
    if durationMs <= 0 { return nil }
    let current = max(currentPositionMs, 0)
    switch action {
    case .seekRelative(let deltaMs): return min(max(current + deltaMs, 0), durationMs)
    case .seekPercent(let fraction): return min(max(Int64(Double(durationMs) * Double(fraction)), 0), durationMs)
    default: return nil
    }
}

enum PlayerKeyboardFocusSettleStep: String, Equatable {
    case requestFocus = "REQUEST_FOCUS"
    case waitStability = "WAIT_STABILITY"
    case settled = "SETTLED"
}

func resolvePlayerKeyboardFocusSettleStep(hasFocus: Bool, elapsedMs: Int64, heldFocusMs: Int64, attempts: Int) -> PlayerKeyboardFocusSettleStep {
    if hasFocus && heldFocusMs >= PLAYER_KEYBOARD_FOCUS_STABLE_HOLD_MS { return .settled }
    if hasFocus && elapsedMs >= PLAYER_KEYBOARD_FOCUS_MAX_SETTLE_MS { return .settled }
    if attempts >= PLAYER_KEYBOARD_FOCUS_MAX_ATTEMPTS { return .settled }
    if hasFocus { return .waitStability }
    return .requestFocus
}

/// 每次焦点重试间隔（毫秒），用于请求焦点循环节流。
func resolvePlayerKeyboardFocusRetryIntervalMs() -> Int64 { PLAYER_KEYBOARD_FOCUS_RETRY_INTERVAL_MS }