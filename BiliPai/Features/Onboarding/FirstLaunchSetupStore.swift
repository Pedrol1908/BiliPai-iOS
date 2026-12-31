import Foundation

/// 上游 FirstLaunchSetupStore.kt 的 Swift 对照：首次启动主题/材质设置流程持久化。
let FIRST_LAUNCH_SETUP_VERSION = 1

enum FirstLaunchSetupStore {
    private static let prefsName = "first_launch_setup"
    private static let keyCompletedVersion = "completed_version"
    private static let keyFullscreenGestureHintShown = "fullscreen_gesture_hint_shown"

    private static var store: UserDefaults {
        UserDefaults(suiteName: prefsName) ?? .standard
    }

    static func isCompleted() -> Bool {
        completedVersion() >= FIRST_LAUNCH_SETUP_VERSION
    }

    static func completedVersion() -> Int {
        store.integer(forKey: keyCompletedVersion)
    }

    static func markCompleted() {
        store.set(FIRST_LAUNCH_SETUP_VERSION, forKey: keyCompletedVersion)
    }

    static func isFullscreenGestureHintShown() -> Bool {
        store.bool(forKey: keyFullscreenGestureHintShown)
    }

    static func markFullscreenGestureHintShown() {
        store.set(true, forKey: keyFullscreenGestureHintShown)
    }

    static func resetForReplay() {
        store.removeObject(forKey: keyCompletedVersion)
    }
}