import Foundation

/// 上游 video/ui/components/CommentEmoteTextField.kt 的 Swift 对照：评论表情输入框（颜色/字号回退 16sp、选区钳制到文本长度、表情仅绘制而不改变 [doge] 缓冲文本）。
struct CommentEmoteSelectionRangeSpec: Equatable { var start: Int; var end: Int }

func resolveCommentEmoteColorHex(styleColorHex: UInt32?, fallbackHex: UInt32) -> UInt32 { styleColorHex ?? fallbackHex }

func resolveCommentEmoteFontSize(fontSizeSp: Float?, fallbackSp: Float = 16) -> Float { fontSizeSp ?? fallbackSp }

func clampCommentEmoteSelection(start: Int, end: Int, textLength: Int) -> CommentEmoteSelectionRangeSpec {
    let maxOffset = max(textLength, 0)
    return CommentEmoteSelectionRangeSpec(start: min(max(start, 0), maxOffset), end: min(max(end, 0), maxOffset))
}

func shouldPreserveCommentEmoteRawBuffer(emoteCount: Int) -> Bool { emoteCount >= 0 }