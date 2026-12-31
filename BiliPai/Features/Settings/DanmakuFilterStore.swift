import Foundation
import Combine

/// 弹幕关键词本地屏蔽（对应上游弹幕屏蔽词/过滤策略）
final class DanmakuFilterStore: ObservableObject {
    static let shared = DanmakuFilterStore()

    @Published var enabled: Bool { didSet { save() } }
    @Published var keywords: [String] { didSet { save() } }

    private let defaults = UserDefaults.standard
    private let prefix = "bilipai.danmakuFilter."

    private init() {
        enabled = defaults.object(forKey: prefix + "enabled") as? Bool ?? true
        keywords = defaults.stringArray(forKey: prefix + "keywords") ?? []
        _ = NotificationCenter.default.addObserver(forName: .settingsBackupRestored, object: nil, queue: .main) { [weak self] _ in
            self?.reload()
        }
    }

    /// 从 UserDefaults 重新载入弹幕屏蔽词（设置备份恢复后刷新）
    func reload() {
        enabled = defaults.object(forKey: prefix + "enabled") as? Bool ?? true
        keywords = defaults.stringArray(forKey: prefix + "keywords") ?? []
    }

    private func save() {
        defaults.set(enabled, forKey: prefix + "enabled")
        defaults.set(keywords, forKey: prefix + "keywords")
    }

    @discardableResult
    func add(_ raw: String) -> Bool {
        let key = raw.trimmingCharacters(in: .whitespacesAndNewlines).lowercased()
        guard !key.isEmpty else { return false }
        guard !keywords.contains(key) else { return true }
        keywords.append(key)
        return true
    }

    func remove(_ value: String) {
        keywords.removeAll { $0 == value }
    }

    func blocks(_ text: String) -> Bool {
        guard enabled, !keywords.isEmpty, !text.isEmpty else { return false }
        let lower = text.lowercased()
        return keywords.contains { !$0.isEmpty && lower.contains($0) }
    }
}