import Foundation

/// 上游 VideoEnhancementConfigLoadGuard.kt 的 Swift 对照：本地修改后拒绝旧配置覆盖。
final class VideoEnhancementConfigLoadGuard {
    private var hasLocalChanges = false
    func markLocalChange() { hasLocalChanges = true }
    func shouldApplyLoadedConfig() -> Bool { !hasLocalChanges }
}