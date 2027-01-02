import Foundation

/// 适配上游 `AdFilterPlugin` / `BiliPaiFeedFilterPlugin` / `.bp` 规则：
/// 用原生 Swift 解析 JSON 或 .bp 文本规则，对首页信息流做关键词 / UP主 / 时长 / 标签过滤，无需 JIT
struct FeedFilterRule: Codable, Identifiable {
    let id: String
    let name: String
    var enabled: Bool
    let keywords: [String]
    let blockedAuthors: [String]
    let minDuration: Int?
    let maxDuration: Int?

    func matches(_ item: FeedItem) -> Bool {
        guard enabled else { return false }
        let title = item.title ?? ""
        let desc = item.desc ?? ""
        if keywords.contains(where: { !$0.isEmpty && (title.localizedCaseInsensitiveContains($0) || desc.localizedCaseInsensitiveContains($0)) }) {
            return true
        }
        if let author = item.owner?.name, blockedAuthors.contains(where: { !$0.isEmpty && author.localizedCaseInsensitiveContains($0) }) {
            return true
        }
        if let duration = item.duration?.value {
            if let min = minDuration, duration < min { return true }
            if let max = maxDuration, duration > max { return true }
        }
        return false
    }
}

final class FeedFilterStore: ObservableObject {
    @Published var rules: [FeedFilterRule] = []
    private let key = "bilipai.filter.rules.v1"

    init() {
        reload()
        _ = NotificationCenter.default.addObserver(forName: .settingsBackupRestored, object: nil, queue: .main) { [weak self] _ in
            self?.reload()
        }
    }

    /// 从 UserDefaults 重新载入过滤规则（设置备份恢复后刷新）
    func reload() {
        if let data = UserDefaults.standard.data(forKey: key),
           let saved = try? JSONDecoder().decode([FeedFilterRule].self, from: data) {
            rules = saved
        } else {
            rules = [FeedFilterRule(id: "default-ads", name: "去广告关键词", enabled: true,
                                    keywords: ["广告", "推广", "赞助", "招商"],
                                    blockedAuthors: [], minDuration: nil, maxDuration: nil)]
        }
    }

    private var adFilterPolicyConfig: AdFilterPluginSpecConfig {
        var config = AdFilterPluginSpecConfig()
        let enabledRules = rules.filter { $0.enabled }
        config.blockedUpNames = enabledRules.flatMap { $0.blockedAuthors }
        config.filterSponsored = enabledRules.contains { rule in rule.keywords.contains { $0.localizedCaseInsensitiveContains("广告") || $0.localizedCaseInsensitiveContains("推广") } }
        config.filterClickbait = enabledRules.contains { rule in rule.keywords.contains { $0.localizedCaseInsensitiveContains("标题党") } }
        return config
    }

    func apply(to items: [FeedItem]) -> [FeedItem] {
        let adConfig = adFilterPolicyConfig
        return items.filter { item in
            if shouldBlockAdFilterPluginSpecUp(config: adConfig, upName: item.owner?.name ?? "", upMid: Int64(item.owner?.mid?.value ?? 0)) { return false }
            return !rules.contains { $0.matches(item) } && !JSPluginRuntime.shared.shouldHide(item)
        }
    }

    /// 文本/作者命中已启用过滤规则（适配上游 ContentFilterScope.DYNAMIC 等非 FeedItem 内容）
    func blocksText(_ text: String, author: String? = nil) -> Bool {
        for rule in rules where rule.enabled {
            if !text.isEmpty, rule.keywords.contains(where: { !$0.isEmpty && text.localizedCaseInsensitiveContains($0) }) { return true }
            if let author, !author.isEmpty, rule.blockedAuthors.contains(where: { !$0.isEmpty && author.localizedCaseInsensitiveContains($0) }) { return true }
        }
        return false
    }

    func addRule(from text: String) -> Bool {
        let trimmed = text.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmed.isEmpty else { return false }
        if let data = trimmed.data(using: .utf8),
           let single = try? JSONDecoder().decode(FeedFilterRule.self, from: data) {
            rules.append(single)
            save()
            return true
        }
        if let data = trimmed.data(using: .utf8),
           let list = try? JSONDecoder().decode([FeedFilterRule].self, from: data) {
            rules.append(contentsOf: list)
            save()
            return true
        }
        // .bp 纯文本：每行一个屏蔽关键词
        let words = trimmed.split(separator: "\n").map { $0.trimmingCharacters(in: .whitespaces) }.filter { !$0.isEmpty }
        guard !words.isEmpty else { return false }
        rules.append(FeedFilterRule(id: UUID().uuidString, name: "导入规则", enabled: true,
                                    keywords: words, blockedAuthors: [], minDuration: nil, maxDuration: nil))
        save()
        return true
    }

    func remove(_ rule: FeedFilterRule) {
        rules.removeAll { $0.id == rule.id }
        save()
    }

    /// 从所有规则中移除指定关键词（过滤记录「放行关键词」使用）
    @discardableResult
    func removeKeyword(_ keyword: String) -> Bool {
        var changed = false
        rules = rules.map { rule in
            let filtered = rule.keywords.filter { $0.caseInsensitiveCompare(keyword) != .orderedSame }
            if filtered.count != rule.keywords.count {
                changed = true
                return FeedFilterRule(id: rule.id, name: rule.name, enabled: rule.enabled, keywords: filtered, blockedAuthors: rule.blockedAuthors, minDuration: rule.minDuration, maxDuration: rule.maxDuration)
            }
            return rule
        }
        if changed { save() }
        return changed
    }

    private func save() {
        if let data = try? JSONEncoder().encode(rules) {
            UserDefaults.standard.set(data, forKey: key)
        }
    }
}