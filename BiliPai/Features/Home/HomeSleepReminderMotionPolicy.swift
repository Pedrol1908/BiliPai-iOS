import Foundation

/// 上游 home/HomeSleepReminderMotion.kt 的 Swift 对照：首页睡眠提醒动效（纵向拖动关闭阈值、速度判定、松开回弹、无障碍降低动效与自动收起）。
struct HomeSleepReminderMotionSpec: Equatable {
    var offsetYPx: Float
    var dismissProgress: Float
    var shouldDismiss: Bool
    var animatesMotion: Bool
    var autoDismissMillis: Int64
}

func resolveHomeSleepReminderMotionSpec(offsetYPx: Float, velocityY: Float, dismissThresholdPx: Float, componentMotionEnabled: Bool, reduceMotion: Bool, autoDismissMillis: Int64 = 8000) -> HomeSleepReminderMotionSpec {
    let offset = max(offsetYPx, 0)
    let threshold = max(dismissThresholdPx, 1)
    let progress = min(offset / threshold, 1)
    let dismiss = progress >= 1 || velocityY >= 1200
    return HomeSleepReminderMotionSpec(offsetYPx: offset, dismissProgress: progress, shouldDismiss: dismiss, animatesMotion: componentMotionEnabled && !reduceMotion, autoDismissMillis: max(autoDismissMillis, 0))
}

func shouldDismissHomeSleepReminderOnBack() -> Bool { true }
func shouldAnimateHomeSleepReminderBounceBack(componentMotionEnabled: Bool, reduceMotion: Bool) -> Bool { componentMotionEnabled && !reduceMotion }