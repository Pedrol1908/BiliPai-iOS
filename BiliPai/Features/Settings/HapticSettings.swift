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

    func likeFeedback() {
        guard enabled, likeEnabled else { return }
        UIImpactFeedbackGenerator(style: .light).impactOccurred()
    }

    func followFeedback() {
        guard enabled, followEnabled else { return }
        UIImpactFeedbackGenerator(style: .medium).impactOccurred()
    }

    func danmakuFeedback() {
        guard enabled, danmakuEnabled else { return }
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
