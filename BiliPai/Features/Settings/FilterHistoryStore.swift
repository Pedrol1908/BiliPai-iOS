import SwiftUI

struct FilterHistoryRecord: Codable, Identifiable {
    let id: UUID
    let kind: String
    let reason: String
    let text: String
    let author: String
    let authorMid: Int?
    let keyword: String?
    let date: Date
}

/// 内容过滤历史记录（适配上游 ContentFilterHistory，本地保留最近 200 条）
@MainActor
final class FilterHistoryStore: ObservableObject {
    static let shared = FilterHistoryStore()
    @Published private(set) var records: [FilterHistoryRecord] = []
    private let key = "bilipai.filter.history.v1"
    private let limit = 200

    private init() {
        load()
        _ = NotificationCenter.default.addObserver(forName: .settingsBackupRestored, object: nil, queue: .main) { [weak self] _ in
            Task { @MainActor in self?.load() }
        }
    }

    func record(kind: String, reason: String, text: String, author: String = "", authorMid: Int? = nil, keyword: String? = nil) {
        let trimmedText = text.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmedText.isEmpty || !author.isEmpty else { return }
        if records.prefix(30).contains(where: { $0.kind == kind && $0.text == trimmedText && $0.reason == reason && $0.author == author && $0.authorMid == authorMid && $0.keyword == keyword }) { return }
        records.insert(FilterHistoryRecord(id: UUID(), kind: kind, reason: reason, text: trimmedText, author: author, authorMid: authorMid, keyword: keyword, date: Date()), at: 0)
        if records.count > limit { records.removeLast(records.count - limit) }
        save()
    }

    /// 放行命中关键词：从信息流规则、弹幕屏蔽词与评论屏蔽词中移除该关键词
    func allowKeyword(_ raw: String) {
        let keyword = raw.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !keyword.isEmpty else { return }
        AppearanceSettings.shared.filterStore.removeKeyword(keyword)
        DanmakuFilterStore.shared.remove(keyword.lowercased())
        CommentBlockStore.shared.keywords.removeAll { $0.caseInsensitiveCompare(keyword) == .orderedSame }
        records.removeAll { $0.keyword?.caseInsensitiveCompare(keyword) == .orderedSame }
        save()
    }

    /// 解除拉黑：从 UP 主黑名单与评论作者屏蔽中移除该 UID
    func unblockAuthor(mid: Int) {
        guard mid > 0 else { return }
        BlockedUpStore.shared.remove(mid: mid)
        CommentBlockStore.shared.authors.removeAll { $0 == String(mid) }
        records.removeAll { $0.authorMid == mid }
        save()
    }

    func remove(id: UUID) {
        records.removeAll { $0.id == id }
        save()
    }

    /// 对视频列表统一应用信息流规则与 UP 主黑名单，并把被隐藏的视频写入过滤记录
    func applyVideoFilters(_ items: [FeedItem]) -> [FeedItem] {
        let filtered = AppearanceSettings.shared.filterStore.apply(to: items).filter { !BlockedUpStore.shared.isBlocked($0.owner?.mid?.value) }
        let keptIDs = Set(filtered.map { $0.id })
        for item in items where !keptIDs.contains(item.id) {
            let title = item.title ?? ""
            let desc = item.desc ?? ""
            var reason = "信息流过滤规则"
            var keyword: String? = nil
            if let rule = AppearanceSettings.shared.filterStore.rules.first(where: { $0.enabled && $0.matches(item) }) {
                reason = "规则：\(rule.name)"
                keyword = rule.keywords.first { !$0.isEmpty && (title.localizedCaseInsensitiveContains($0) || desc.localizedCaseInsensitiveContains($0)) }
            } else if BlockedUpStore.shared.isBlocked(item.owner?.mid?.value) {
                reason = "UP 主黑名单"
            } else if JSPluginRuntime.shared.shouldHide(item) {
                reason = "JS 过滤器"
            }
            record(kind: "视频", reason: reason, text: title, author: item.owner?.name ?? "", authorMid: item.owner?.mid?.value, keyword: keyword)
        }
        return filtered
    }

    /// 过滤历史页面规格（空态 / 可清空 / 可撤销 由 `ContentFilterHistoryScreenPolicy` 统一判定）
    var screenSpec: ContentFilterHistoryScreenSpec {
        let entries = records.map { record in
            ContentFilterHistoryEntrySpec(id: record.id.uuidString, source: record.kind, ruleLabel: record.reason, matchedAtMillis: Int64(record.date.timeIntervalSince1970 * 1000))
        }
        return resolveContentFilterHistoryScreenSpec(entries: entries, isLoading: false)
    }

    /// 撤销最后一条（保留除指定 id 外的条目）
    func undoEntry(id: UUID) {
        let entries = records.map { record in
            ContentFilterHistoryEntrySpec(id: record.id.uuidString, source: record.kind, ruleLabel: record.reason, matchedAtMillis: Int64(record.date.timeIntervalSince1970 * 1000))
        }
        let remainingIDs = Set(resolveContentFilterHistoryAfterUndo(entries: entries, removingId: id.uuidString).map { $0.id })
        records.removeAll { remainingIDs.contains($0.id.uuidString) }
        save()
    }

    func clear(kind: String? = nil) {
        if let kind { records.removeAll { $0.kind == kind } } else { records.removeAll() }
        save()
    }

    private func load() {
        if let data = UserDefaults.standard.data(forKey: key),
           let saved = try? JSONDecoder().decode([FilterHistoryRecord].self, from: data) {
            records = saved
        }
    }

    private func save() {
        if let data = try? JSONEncoder().encode(records) {
            UserDefaults.standard.set(data, forKey: key)
        }
    }
}

struct FilterHistoryView: View {
    @ObservedObject private var store = FilterHistoryStore.shared
    @State private var kind = "全部"
    private let kinds = ["全部", "视频", "评论", "弹幕", "动态"]

    private var filtered: [FilterHistoryRecord] {
        kind == "全部" ? store.records : store.records.filter { $0.kind == kind }
    }

    var body: some View {
        VStack(spacing: 0) {
            Picker("类型", selection: $kind) {
                ForEach(kinds, id: \.self) { Text($0).tag($0) }
            }
            .pickerStyle(.segmented)
            .padding(.horizontal).padding(.vertical, 8)
            if filtered.isEmpty {
                FeedStateView(message: "暂无过滤记录", retry: nil)
            } else {
                List(filtered) { record in
                    VStack(alignment: .leading, spacing: 4) {
                        HStack(spacing: 6) {
                            Text(record.kind)
                                .font(.caption2.weight(.bold))
                                .padding(.horizontal, 6).padding(.vertical, 2)
                                .background(BiliPalette.rose.opacity(0.15), in: Capsule())
                                .foregroundStyle(BiliPalette.rose)
                            Text(record.reason).font(.caption).foregroundStyle(.secondary)
                            Spacer()
                            Text(Self.dateText(record.date)).font(.caption2).foregroundStyle(.secondary)
                        }
                        if !record.text.isEmpty { Text(record.text).font(.subheadline).lineLimit(3) }
                        if !record.author.isEmpty { Text("作者：\(record.author)").font(.caption).foregroundStyle(.secondary) }
                        if let keyword = record.keyword, !keyword.isEmpty {
                            Text("命中关键词：\(keyword)").font(.caption2).foregroundStyle(.secondary)
                        }
                        if record.keyword != nil || record.authorMid != nil {
                            HStack(spacing: 14) {
                                if let keyword = record.keyword, !keyword.isEmpty {
                                    Button("放行关键词") { store.allowKeyword(keyword) }
                                        .foregroundStyle(BiliPalette.sky)
                                }
                                if let mid = record.authorMid, mid > 0 {
                                    Button("解除拉黑") { store.unblockAuthor(mid: mid) }
                                        .foregroundStyle(BiliPalette.rose)
                                }
                                Spacer()
                                Button("忽略") { store.remove(id: record.id) }
                                    .foregroundStyle(.secondary)
                            }
                            .font(.caption.weight(.semibold))
                            .buttonStyle(.borderless)
                        }
                    }
                    .padding(.vertical, 2)
                }
                .listStyle(.plain)
            }
        }
        .navigationTitle("过滤记录")
        .navigationBarTitleDisplayMode(.inline)
        .toolbar {
            ToolbarItem(placement: .topBarTrailing) {
                Menu {
                    Button(role: .destructive) {
                        store.clear(kind: kind == "全部" ? nil : kind)
                    } label: {
                        Label(kind == "全部" ? "清空全部记录" : "清空\(kind)记录", systemImage: "trash")
                    }
                    .disabled(!store.screenSpec.canClearAll)
                } label: {
                    Image(systemName: "ellipsis.circle")
                }
            }
        }
    }

    static func dateText(_ date: Date) -> String {
        let formatter = DateFormatter()
        formatter.dateFormat = "MM-dd HH:mm"
        return formatter.string(from: date)
    }
}
