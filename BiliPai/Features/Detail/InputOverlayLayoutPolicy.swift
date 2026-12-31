import Foundation

/// 上游 InputOverlayLayoutPolicy.kt 的 Swift 对照：宽窗口输入弹层最大宽度 640dp。
enum InputOverlayLayoutPolicy {
    static func resolveBottomInputOverlayMaxWidthDp(windowWidthDp: Int) -> Int {
        windowWidthDp < 600 ? windowWidthDp : 640
    }
}