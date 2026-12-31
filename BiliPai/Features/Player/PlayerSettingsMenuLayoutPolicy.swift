import Foundation

/// 上游 PlayerSettingsMenuLayoutPolicy.kt 的 Swift 对照：播放器设置菜单最大宽高。
struct PlayerSettingsMenuLayout: Equatable {
    let maxWidthDp: Int
    let maxHeightDp: Int
}

enum PlayerSettingsMenuLayoutPolicy {
    static func resolve(screenWidthDp: Int, screenHeightDp: Int) -> PlayerSettingsMenuLayout {
        let landscape = screenWidthDp > screenHeightDp
        let width = min(landscape ? 280 : 264, screenWidthDp - 32)
        return PlayerSettingsMenuLayout(maxWidthDp: max(width, 1), maxHeightDp: max(screenHeightDp - 32, 1))
    }
}