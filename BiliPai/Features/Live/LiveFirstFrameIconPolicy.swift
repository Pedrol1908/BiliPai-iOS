import Foundation

/// 上游 live/LiveFirstFrameIcon.kt 的 Swift 对照：首帧模式使用 F 字标记，24dp 网格、EvenOdd 填充、与普通封面图片图标区分。
struct LiveFirstFrameIconSpec: Equatable {
    var name: String = "LiveFirstFrame"
    var widthDp: Int = 24
    var heightDp: Int = 24
    var viewportWidth: Float = 24
    var viewportHeight: Float = 24
    var glyph: String = "F"
    var fillType: String = "EVEN_ODD"
    var cornerRadius: Float = 2
}

func resolveLiveFirstFrameIconSpec() -> LiveFirstFrameIconSpec { LiveFirstFrameIconSpec() }

func shouldUseLiveFirstFrameIcon(isFirstFrameMode: Bool) -> Bool { isFirstFrameMode }