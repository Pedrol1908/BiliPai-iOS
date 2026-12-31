import Foundation

/// 上游 SettingsEntranceMotionPolicy.kt 的 Swift 对照：设置入口卡片动效等级与启动条件。
enum SettingsMotionTier: Equatable { case enhanced, normal, reduced }

enum SettingsEntranceMotionPolicy {
    static func resolveAnimationSettingsCardMotionTier(baseTier: SettingsMotionTier, cardAnimationEnabled: Bool) -> SettingsMotionTier {
        cardAnimationEnabled ? baseTier : .reduced
    }

    static func shouldStartSettingsEntrance(entranceEnabled: Bool, navigationTransitionRunning: Bool) -> Bool {
        entranceEnabled && !navigationTransitionRunning
    }
}