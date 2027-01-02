import Foundation

/// 上游 video/ui/components/VideoActionSuccessHaptic.kt 的 Swift 对照：成功事件即时触感确认；页面隐藏/后台/失焦时丢弃，不在恢复后补振。
enum VideoActionSuccessHapticPolicy {
    static let hapticStrength = "MEDIUM"
    static let scene = "VIDEO_ACTIONS"

    static func shouldPlay(isVisible: Bool) -> Bool { isVisible }
    static func resolveHapticType(isVisible: Bool) -> String? { isVisible ? hapticStrength : nil }
}