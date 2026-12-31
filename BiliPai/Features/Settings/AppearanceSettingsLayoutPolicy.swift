import Foundation
import CoreGraphics

/// 上游 AppearanceSettingsLayoutPolicy.kt 的 Swift 对照：外观设置页底部留白。
enum AppearanceSettingsLayoutPolicy {
    static let extraBottomPaddingExpandable: CGFloat = 96
    static let extraBottomPaddingCompact: CGFloat = 24

    static func resolveAppearanceBottomPadding(navigationBarsBottom: CGFloat, expandableSectionEnabled: Bool) -> CGFloat {
        let extra = expandableSectionEnabled ? extraBottomPaddingExpandable : extraBottomPaddingCompact
        return navigationBarsBottom + extra
    }
}
