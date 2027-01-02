import Foundation
import Combine

/// 弹幕关键词本地屏蔽（对应上游弹幕屏蔽词/过滤策略）
final class DanmakuFilterStore: ObservableObject {
    static let shared = DanmakuFilterStore()

    @Published var enabled: Bool { didSet { save() } }
    @Published var keywords: [String] { didSet { save() } }
    @Published var blockedUserIds: String { didSet { save() } }
    @Published var highlightKeywords: String { didSet { save() } }

    private let defaults = UserDefaults.standard
    private let prefix = "bilipai.danmakuFilter."

    private init() {
        enabled = defaults.object(forKey: prefix + "enabled") as? Bool ?? true
        keywords = defaults.stringArray(forKey: prefix + "keywords") ?? []
        blockedUserIds = defaults.string(forKey: prefix + "blockedUserIds") ?? ""
        highlightKeywords = defaults.string(forKey: prefix + "highlightKeywords") ?? ""
        _ = NotificationCenter.default.addObserver(forName: .settingsBackupRestored, object: nil, queue: .main) { [weak self] _ in
            self?.reload()
        }
    }

    /// 从 UserDefaults 重新载入弹幕屏蔽词（设置备份恢复后刷新）
    func reload() {
        enabled = defaults.object(forKey: prefix + "enabled") as? Bool ?? true
        keywords = defaults.stringArray(forKey: prefix + "keywords") ?? []
        blockedUserIds = defaults.string(forKey: prefix + "blockedUserIds") ?? ""
        highlightKeywords = defaults.string(forKey: prefix + "highlightKeywords") ?? ""
    }

    private func save() {
        defaults.set(enabled, forKey: prefix + "enabled")
        defaults.set(keywords, forKey: prefix + "keywords")
        defaults.set(blockedUserIds, forKey: prefix + "blockedUserIds")
        defaults.set(highlightKeywords, forKey: prefix + "highlightKeywords")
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

    /// 弹幕增强：按用户 ID 屏蔽（复用 `DanmakuEnhancePluginPolicy` 的 相等/前缀/包含 规则）
    func blocksUser(_ userId: String) -> Bool {
        isDanmakuEnhancePluginSpecUserBlocked(userId: userId, blockedUsersCache: splitDanmakuEnhancePluginSpecKeywords(blockedUserIds))
    }

    /// 弹幕增强：同传/高亮关键词样式（复用 `DanmakuEnhancePluginPolicy` 的金色高亮样式）
    func highlightStyle(for text: String) -> DanmakuEnhancePluginSpecStyle? {
        let config = DanmakuEnhancePluginSpecConfig(enableFilter: enabled, enableHighlight: true, blockedKeywords: "", blockedUserIds: blockedUserIds, highlightKeywords: highlightKeywords)
        return resolveDanmakuEnhancePluginSpecStyle(config: config, content: text, highlightKeywordsCache: splitDanmakuEnhancePluginSpecKeywords(highlightKeywords))
    }

    var blockedUserCount: Int {
        resolveDanmakuEnhancePluginSpecBlockedUserCount(blockedUserIds: blockedUserIds)
    }

    func blocks(_ text: String) -> Bool {
        guard enabled, !keywords.isEmpty, !text.isEmpty else { return false }
        let lower = text.lowercased()
        return keywords.contains { !$0.isEmpty && lower.contains($0) }
    }
}