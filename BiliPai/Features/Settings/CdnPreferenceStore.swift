import Foundation
import Combine

/// 播放 CDN 线路偏好（对齐上游 PlaybackCdnPreference 的 iOS 等效实现：自动主线路 / 备用线路优先）
final class CdnPreferenceStore: ObservableObject {
    static let shared = CdnPreferenceStore()
    @Published var mode: String { didSet { UserDefaults.standard.set(mode, forKey: "bilipai.cdn.mode") } }

    private init() {
        mode = UserDefaults.standard.string(forKey: "bilipai.cdn.mode") ?? "auto"
        _ = NotificationCenter.default.addObserver(forName: .settingsBackupRestored, object: nil, queue: .main) { [weak self] _ in
            self?.reload()
        }
    }

    var useBackup: Bool { mode == "backup" }

    func reload() {
        mode = UserDefaults.standard.string(forKey: "bilipai.cdn.mode") ?? "auto"
    }
}
