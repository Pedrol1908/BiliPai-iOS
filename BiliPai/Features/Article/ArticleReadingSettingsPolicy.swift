import Foundation

/// 上游 article/ArticleReadingSettingsDialog.kt 的 Swift 对照：文章阅读设置（字号档位/行距档位/选中标记与预览文案）。
struct ArticleReadingSettingsPolicyPreferences: Equatable {
    var fontSizeSp: Int = 17
    var lineSpacingPercent: Int = 115
}

let ARTICLE_FONT_SIZE_PRESETS: [Int] = [14, 15, 16, 17, 18, 20, 22, 24]
let ARTICLE_LINE_SPACING_PRESETS: [Int] = [115, 130, 160]

func resolveArticleLineSpacingLabel(_ spacingPercent: Int) -> String {
    switch spacingPercent {
    case 115: return "舒展"
    case 130: return "宽松"
    default: return "标准"
    }
}

func resolveArticleReadingOptionLabel(_ value: String, selected: Bool) -> String {
    (selected ? "✓ " : "") + value
}

func isArticleReadingFontSizeSelected(_ preferences: ArticleReadingSettingsPolicyPreferences, fontSizeSp: Int) -> Bool {
    preferences.fontSizeSp == fontSizeSp
}

func isArticleReadingLineSpacingSelected(_ preferences: ArticleReadingSettingsPolicyPreferences, spacingPercent: Int) -> Bool {
    preferences.lineSpacingPercent == spacingPercent
}

/// 点击档位后返回复制的新偏好；超出预设范围仍允许原值（保持兼容旧设置）。
func applyArticleReadingPreferences(_ preferences: ArticleReadingSettingsPolicyPreferences, fontSizeSp: Int? = nil, lineSpacingPercent: Int? = nil) -> ArticleReadingSettingsPolicyPreferences {
    var copy = preferences
    if let size = fontSizeSp { copy.fontSizeSp = size }
    if let spacing = lineSpacingPercent { copy.lineSpacingPercent = spacing }
    return copy
}

func resolveArticleReadingMaxDialogHeightDp() -> Int { 420 }