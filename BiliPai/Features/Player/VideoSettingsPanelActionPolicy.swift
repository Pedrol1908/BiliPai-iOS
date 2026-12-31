import Foundation

/// 上游 VideoSettingsPanelActionPolicy.kt 的 Swift 对照：播放器设置面板操作按钮尺寸。
struct VideoSettingsPanelActionPolicy: Equatable {
    let rowItemSpacingDp: Int
    let pillHeightDp: Int
    let pillMinWidthDp: Int
    let pillHorizontalPaddingDp: Int
    let pillIconSizeDp: Int
}

enum VideoSettingsPanelActionPolicyResolver {
    static func resolve(widthDp: Int) -> VideoSettingsPanelActionPolicy {
        if widthDp >= 840 {
            return VideoSettingsPanelActionPolicy(rowItemSpacingDp: 12, pillHeightDp: 50, pillMinWidthDp: 136, pillHorizontalPaddingDp: 16, pillIconSizeDp: 19)
        }
        if widthDp >= 600 {
            return VideoSettingsPanelActionPolicy(rowItemSpacingDp: 12, pillHeightDp: 48, pillMinWidthDp: 126, pillHorizontalPaddingDp: 16, pillIconSizeDp: 18)
        }
        return VideoSettingsPanelActionPolicy(rowItemSpacingDp: 10, pillHeightDp: 46, pillMinWidthDp: 116, pillHorizontalPaddingDp: 14, pillIconSizeDp: 18)
    }
}