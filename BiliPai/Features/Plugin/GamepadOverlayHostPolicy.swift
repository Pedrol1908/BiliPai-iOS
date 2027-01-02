import Foundation

/// 上游 plugin/GamepadOverlayHost.kt 的 Swift 对照：手柄键位提示浮层（手柄连接时显示、虚拟光标位置、按键提示、导航栏内边距与隐藏）。
struct GamepadOverlayHostSpec: Equatable {
    var visible: Bool
    var connectedGamepadCount: Int
    var cursorX: Float
    var cursorY: Float
    var showsKeyHints: Bool
    var appliesNavigationBarPadding: Bool = true
    var hidesAfterIdleMs: Int64 = 4000
}

func resolveGamepadOverlayHostSpec(connectedCount: Int, gamepadEnabled: Bool, cursorX: Float, cursorY: Float, screenWidth: Float, screenHeight: Float) -> GamepadOverlayHostSpec {
    let count = max(connectedCount, 0)
    let visible = gamepadEnabled && count > 0
    let x = visible ? min(max(cursorX, 0), max(screenWidth, 0)) : 0
    let y = visible ? min(max(cursorY, 0), max(screenHeight, 0)) : 0
    return GamepadOverlayHostSpec(visible: visible, connectedGamepadCount: count, cursorX: x, cursorY: y, showsKeyHints: visible)
}

func shouldHideGamepadOverlay(idleMs: Int64, delayMs: Int64 = 4000) -> Bool { idleMs >= delayMs }