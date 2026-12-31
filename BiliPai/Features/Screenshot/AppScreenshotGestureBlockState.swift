import Foundation
import Combine

/// 上游 AppScreenshotGestureBlockState.kt 的 Swift 对照：全屏播放器锁定状态阻止截图手势。
final class AppScreenshotGestureBlockState: ObservableObject {
    static let shared = AppScreenshotGestureBlockState()
    @Published var fullscreenPlayerLocked = false
    private init() {}
}