import Foundation
import CoreGraphics

/// 上游 SettingsVisualSpec.kt 的 Swift 对照：设置页视觉尺寸规范。
struct SettingsVisualSpec: Equatable {
    var screenHorizontalPadding: CGFloat = 16
    var sectionTopSpacing: CGFloat = 20
    var sectionBottomSpacing: CGFloat = 8
    var groupCornerRadius: CGFloat = 14
    var categoryIconBubbleSize: CGFloat = 36
    var categoryIconSize: CGFloat = 20
    var categoryRowVerticalPadding: CGFloat = 12
}

enum SettingsPageScrollHost {
    case lazyVStack, external
}

enum SettingsVisualSpecResolver {
    static func resolve() -> SettingsVisualSpec { SettingsVisualSpec() }
}
