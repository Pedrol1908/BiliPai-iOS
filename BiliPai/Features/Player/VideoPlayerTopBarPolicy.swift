import Foundation

/// 上游 VideoPlayerTopBarPolicy.kt 的 Swift 对照：全屏播放器 Home 按钮无回调时回退返回。
enum VideoPlayerTopBarPolicy {
    static func resolveOverlayHomeClick(onBack: @escaping () -> Void, onHomeClick: (() -> Void)?) -> () -> Void {
        onHomeClick ?? onBack
    }
}