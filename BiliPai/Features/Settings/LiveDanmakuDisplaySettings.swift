import Foundation
import Combine

/// 直播弹幕显示设置（对齐上游 LiveDanmakuAdvancedSettings 的 iOS 等效实现：字号/不透明度/显示行数）
final class LiveDanmakuDisplaySettings: ObservableObject {
    static let shared = LiveDanmakuDisplaySettings()
    @Published var fontScale: Double { didSet { UserDefaults.standard.set(fontScale, forKey: "bilipai.live.danmaku.fontScale") } }
    @Published var opacity: Double { didSet { UserDefaults.standard.set(opacity, forKey: "bilipai.live.danmaku.opacity") } }
    @Published var maxLines: Int { didSet { UserDefaults.standard.set(maxLines, forKey: "bilipai.live.danmaku.maxLines") } }
    @Published var showDanmaku: Bool { didSet { UserDefaults.standard.set(showDanmaku, forKey: "bilipai.live.danmaku.show") } }

    private init() {
        let u = UserDefaults.standard
        fontScale = min(max(u.object(forKey: "bilipai.live.danmaku.fontScale") as? Double ?? 1.0, 0.8), 1.6)
        opacity = min(max(u.object(forKey: "bilipai.live.danmaku.opacity") as? Double ?? 0.85, 0.3), 1.0)
        maxLines = min(max(u.object(forKey: "bilipai.live.danmaku.maxLines") as? Int ?? 5, 3), 10)
        showDanmaku = u.object(forKey: "bilipai.live.danmaku.show") as? Bool ?? true
        _ = NotificationCenter.default.addObserver(forName: .settingsBackupRestored, object: nil, queue: .main) { [weak self] _ in
            self?.reload()
        }
    }

    func reload() {
        let u = UserDefaults.standard
        fontScale = min(max(u.object(forKey: "bilipai.live.danmaku.fontScale") as? Double ?? 1.0, 0.8), 1.6)
        opacity = min(max(u.object(forKey: "bilipai.live.danmaku.opacity") as? Double ?? 0.85, 0.3), 1.0)
        maxLines = min(max(u.object(forKey: "bilipai.live.danmaku.maxLines") as? Int ?? 5, 3), 10)
        showDanmaku = u.object(forKey: "bilipai.live.danmaku.show") as? Bool ?? true
    }
}
