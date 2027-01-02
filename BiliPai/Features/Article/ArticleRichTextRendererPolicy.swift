import Foundation

/// 上游 article/ArticleRichTextRenderer.kt 的 Swift 对照：专栏正文行内富文本样式解析（字号/颜色/加粗/斜体/删除线/链接）与可读文字色回退。
struct ArticleTextSpanInput: Equatable {
    var text: String
    var fontSizeSp: Float? = nil
    var colorHex: UInt32? = nil
    var colorAlpha: Float = 1
    var bold: Bool = false
    var italic: Bool = false
    var strikethrough: Bool = false
    var link: String? = nil
}

struct ArticleResolvedSpan: Equatable {
    var text: String
    var fontSizeSp: Float
    var colorHex: UInt32
    var bold: Bool
    var italic: Bool
    var strikethrough: Bool
    var underline: Bool
    var link: String?
}

/// 候选颜色与背景对比度不足时依次回退默认色、黑、白。
func resolveArticleTextColor(candidate: UInt32?, defaultColor: UInt32, backgroundColor: UInt32?) -> UInt32 {
    let requested = candidate ?? defaultColor
    guard let bg = backgroundColor else { return requested }
    let bgColor = AppRGBA(hex: bg)
    for color in [requested, defaultColor, 0x000000, 0xFFFFFF] {
        if AppRGBA(hex: color).contrastRatio(with: bgColor) >= 4.5 { return color }
    }
    return defaultColor
}

func hasArticleTextSpanStyle(_ span: ArticleTextSpanInput) -> Bool {
    span.fontSizeSp != nil || span.colorHex != nil || span.bold || span.italic || span.strikethrough || span.link != nil
}

func resolveArticleResolvedSpans(spans: [ArticleTextSpanInput], defaultColor: UInt32, baseFontSize: Float, explicitFontScale: Float = 1, backgroundColor: UInt32? = nil) -> [ArticleResolvedSpan] {
    spans.filter { !$0.text.isEmpty }.map { span in
        ArticleResolvedSpan(text: span.text, fontSizeSp: (span.fontSizeSp ?? baseFontSize) * explicitFontScale, colorHex: resolveArticleTextColor(candidate: span.colorHex, defaultColor: defaultColor, backgroundColor: backgroundColor), bold: span.bold, italic: span.italic, strikethrough: span.strikethrough, underline: span.link != nil, link: span.link)
    }
}

func plainArticleText(spans: [ArticleTextSpanInput]) -> String {
    spans.map { $0.text }.joined()
}