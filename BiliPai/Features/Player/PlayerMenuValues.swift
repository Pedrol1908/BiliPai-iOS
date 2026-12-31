import Foundation

/// 上游 PlayerMenuValues.kt 的 Swift 对照：播放器菜单开关与定时文案。
struct PlayerMenuAction {
    let title: String
    let run: () -> Void
    var currentValue: String? = nil
}

enum PlayerMenuValues {
    static func toggleValue(_ enabled: Bool) -> String { enabled ? "开启" : "关闭" }
    static func formatTimerValue(minutes: Int?) -> String {
        guard let minutes else { return "未设置" }
        return "\(minutes) 分钟"
    }
}