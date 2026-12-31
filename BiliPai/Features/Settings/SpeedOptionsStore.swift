import Foundation
import Combine

/// 播放倍速菜单选项（适配上游 PlaybackSpeedOptionsMenuPreference：可增删倍速选项并持久化）
final class SpeedOptionsStore: ObservableObject {
    static let shared = SpeedOptionsStore()
    @Published private(set) var options: [Double] = []
    private let key = "bilipai.speed.options"
    static let presets: [Double] = [0.5, 0.75, 1.0, 1.25, 1.5, 1.75, 2.0, 2.5, 3.0]

    private init() {
        if let saved = UserDefaults.standard.array(forKey: key) as? [Double], !saved.isEmpty {
            options = saved
        } else {
            options = [0.75, 1.0, 1.25, 1.5, 2.0]
        }
        _ = NotificationCenter.default.addObserver(forName: .settingsBackupRestored, object: nil, queue: .main) { [weak self] _ in
            self?.reload()
        }
    }

    func add(_ rate: Double) {
        let clamped = min(max(rate, 0.25), 4.0)
        guard !options.contains(where: { abs($0 - clamped) < 0.001 }) else { return }
        options.append(clamped)
        options.sort()
        save()
    }

    func remove(_ rate: Double) {
        guard options.count > 1 else { return }
        options.removeAll { abs($0 - rate) < 0.001 }
        save()
    }

    func reload() {
        if let saved = UserDefaults.standard.array(forKey: key) as? [Double], !saved.isEmpty {
            options = saved
        }
    }

    private func save() {
        UserDefaults.standard.set(options, forKey: key)
    }
}
