import Foundation

/// 上游 live/components/LiveMedalBadge.kt 的 Swift 对照：直播粉丝勋章文案（名称 + 粗体等级）、10sp 字号与 6/3dp 内边距。
struct LiveMedalBadgeSpec: Equatable {
    var name: String
    var level: Int
    var fontSizeSp: Float = 10
    var lineHeightSp: Float = 10
    var horizontalPaddingDp: Float = 6
    var verticalPaddingDp: Float = 3
    var levelFontWeightBold: Bool = true
}

func resolveLiveMedalBadgeText(name: String, level: Int) -> String {
    "\(name) \(level)"
}

func resolveLiveMedalBadgeSize(textWidth: Float, textHeight: Float) -> (width: Float, height: Float) {
    (max(textWidth, 0) + 12, max(textHeight, 0) + 6)
}

func shouldUseBoldLevelInLiveMedal() -> Bool { true }