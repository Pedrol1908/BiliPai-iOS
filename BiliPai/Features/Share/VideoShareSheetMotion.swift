import Foundation

/// 上游 VideoShareSheetMotion.kt 的 Swift 对照：横屏宽屏视频分享使用侧边弹层。
enum VideoShareModalPresentation: Equatable { case sideSheet }

enum VideoShareSheetMotion {
    static func videoSharePresentation(isLandscape: Bool) -> VideoShareModalPresentation? {
        isLandscape ? .sideSheet : nil
    }

    static func isLandscapeVideoShare(screenWidthDp: Int, isLandscape: Bool) -> Bool {
        isLandscape && screenWidthDp >= 600
    }
}