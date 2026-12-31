import Foundation

/// 上游 FineScrubbingGuide.kt 的 Swift 对照：精细拖动首次引导进程内只展示一次（不持久化用户偏好）。
let FINE_GUIDE_DURATION_MS: Int64 = 1_500
let FINE_OFFER_KEY = "player_fine_scrubbing"

final class FineScrubbingGuideState {
    static let shared = FineScrubbingGuideState()
    private let lock = NSLock()
    private var shown = false

    func shouldShowOnce() -> Bool {
        lock.lock(); defer { lock.unlock() }
        if shown { return false }
        shown = true
        return true
    }

    func markShown() {
        lock.lock(); defer { lock.unlock() }
        shown = true
    }

    func resetForTesting() {
        lock.lock(); defer { lock.unlock() }
        shown = false
    }
}