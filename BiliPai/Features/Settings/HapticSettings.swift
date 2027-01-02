import UIKit
import Combine

/// 触感反馈设置（适配上游 HapticScenePreference：总开关 + 点赞/关注/弹幕场景开关）
final class HapticSettings: ObservableObject {
    static let shared = HapticSettings()

    @Published var enabled: Bool { didSet { UserDefaults.standard.set(enabled, forKey: "bilipai.haptic.enabled") } }
    @Published var likeEnabled: Bool { didSet { UserDefaults.standard.set(likeEnabled, forKey: "bilipai.haptic.like") } }
    @Published var followEnabled: Bool { didSet { UserDefaults.standard.set(followEnabled, forKey: "bilipai.haptic.follow") } }
    @Published var danmakuEnabled: Bool { didSet { UserDefaults.standard.set(danmakuEnabled, forKey: "bilipai.haptic.danmaku") } }

    private init() {
        let u = UserDefaults.standard
        enabled = u.object(forKey: "bilipai.haptic.enabled") as? Bool ?? true
        likeEnabled = u.object(forKey: "bilipai.haptic.like") as? Bool ?? true
        followEnabled = u.object(forKey: "bilipai.haptic.follow") as? Bool ?? true
        danmakuEnabled = u.object(forKey: "bilipai.haptic.danmaku") as? Bool ?? true
        _ = NotificationCenter.default.addObserver(forName: .settingsBackupRestored, object: nil, queue: .main) { [weak self] _ in
            self?.reload()
        }
    }

    func impact(_ style: UIImpactFeedbackGenerator.FeedbackStyle = .light) {
        guard enabled else { return }
        UIImpactFeedbackGenerator(style: style).impactOccurred()
    }

    /// 逐场景有效开关：由 `HapticScenePreferencePolicy` 统一计算 全局 && 场景。
    func isSceneEffective(_ sceneId: String, sceneEnabled: Bool) -> Bool {
        resolveHapticScenePreferenceSpec(sceneId: sceneId, title: sceneId, description: "", enabled: sceneEnabled, globalEnabled: enabled).effectiveEnabled
    }

    /// 通过策略层更新单个场景开关并写回各持久化字段。
    func setScene(_ sceneId: String, enabled value: Bool) {
        let next = resolveHapticSceneToggle(sceneId: sceneId, current: ["like": likeEnabled, "follow": followEnabled, "danmaku": danmakuEnabled], newValue: value)
        if let v = next["like"] { likeEnabled = v }
        if let v = next["follow"] { followEnabled = v }
        if let v = next["danmaku"] { danmakuEnabled = v }
    }

    /// 当前全局开关下真正生效的场景列表。
    func effectiveScenes() -> [String] {
        resolveHapticScenesEffective([("like", likeEnabled), ("follow", followEnabled), ("danmaku", danmakuEnabled)], globalEnabled: enabled)
    }

    func likeFeedback() {
        guard isSceneEffective("like", sceneEnabled: likeEnabled) else { return }
        UIImpactFeedbackGenerator(style: .light).impactOccurred()
    }

    func followFeedback() {
        guard isSceneEffective("follow", sceneEnabled: followEnabled) else { return }
        UIImpactFeedbackGenerator(style: .medium).impactOccurred()
    }

    func danmakuFeedback() {
        guard isSceneEffective("danmaku", sceneEnabled: danmakuEnabled) else { return }
        UISelectionFeedbackGenerator().selectionChanged()
    }

    func reload() {
        let u = UserDefaults.standard
        enabled = u.object(forKey: "bilipai.haptic.enabled") as? Bool ?? true
        likeEnabled = u.object(forKey: "bilipai.haptic.like") as? Bool ?? true
        followEnabled = u.object(forKey: "bilipai.haptic.follow") as? Bool ?? true
        danmakuEnabled = u.object(forKey: "bilipai.haptic.danmaku") as? Bool ?? true
    }
}