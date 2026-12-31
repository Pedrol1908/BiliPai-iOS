import Foundation
import Combine

/// 视频字幕样式设置（字号缩放/背景不透明度）
final class SubtitleDisplaySettings: ObservableObject {
    static let shared = SubtitleDisplaySettings()
    @Published var fontScale: Double { didSet { UserDefaults.standard.set(fontScale, forKey: "bilipai.subtitle.fontScale") } }
    @Published var backgroundOpacity: Double { didSet { UserDefaults.standard.set(backgroundOpacity, forKey: "bilipai.subtitle.bgOpacity") } }
    @Published var delaySeconds: Double { didSet { UserDefaults.standard.set(delaySeconds, forKey: "bilipai.subtitle.delay") } }

    private init() {
        let u = UserDefaults.standard
        fontScale = min(max(u.object(forKey: "bilipai.subtitle.fontScale") as? Double ?? 1.0, 0.8), 1.6)
        backgroundOpacity = min(max(u.object(forKey: "bilipai.subtitle.bgOpacity") as? Double ?? 0.62, 0.2), 0.9)
        delaySeconds = min(max(u.object(forKey: "bilipai.subtitle.delay") as? Double ?? 0.0, -2.0), 2.0)
        _ = NotificationCenter.default.addObserver(forName: .settingsBackupRestored, object: nil, queue: .main) { [weak self] _ in
            self?.reload()
        }
    }

    func reload() {
        let u = UserDefaults.standard
        fontScale = min(max(u.object(forKey: "bilipai.subtitle.fontScale") as? Double ?? 1.0, 0.8), 1.6)
        backgroundOpacity = min(max(u.object(forKey: "bilipai.subtitle.bgOpacity") as? Double ?? 0.62, 0.2), 0.9)
        delaySeconds = min(max(u.object(forKey: "bilipai.subtitle.delay") as? Double ?? 0.0, -2.0), 2.0)
    }
}
