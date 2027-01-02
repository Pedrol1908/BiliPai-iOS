import Foundation

/// 上游 video/ui/overlay/PlayerActionCountBadge.kt 的 Swift 对照：播放器操作计数角标（顶部/左/右溢出钳制、设置开关控制显隐、等宽数字与阴影文字）。
struct PlayerActionCountBadgeOverflow: Equatable {
    var top: Float = 6
    var start: Float = 4
    var end: Float = 4
    var bottom: Float = 4
}

func resolvePlayerActionCountOverflow() -> PlayerActionCountBadgeOverflow { PlayerActionCountBadgeOverflow() }

func resolvePlayerActionCountBadgeText(count: Int, enabled: Bool) -> String? {
    guard enabled, count > 0 else { return nil }
    if count >= 10000 {
        let value = Double(count) / 10000
        return String(format: "%.1f万", value).replacingOccurrences(of: ".0万", with: "万")
    }
    return "\(count)"
}

func shouldUseTabularNumbersForPlayerActionCount() -> Bool { true }
func shouldApplyShadowToPlayerActionCountText() -> Bool { true }