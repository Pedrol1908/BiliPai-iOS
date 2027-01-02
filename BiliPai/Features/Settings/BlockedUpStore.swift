import SwiftUI

struct BlockedUp: Codable, Identifiable {
    var id: Int { mid }
    let mid: Int
    let name: String
    let face: String?
    let date: Date?
}

/// UP 主本地黑名单（适配上游 BlockedUpRepository / BlockedListScreen）
@MainActor
final class BlockedUpStore: ObservableObject {
    static let shared = BlockedUpStore()
    @Published private(set) var items: [BlockedUp] = []
    private let key = "bilipai.blockedUp.v1"

    private init() {
        load()
        _ = NotificationCenter.default.addObserver(forName: .settingsBackupRestored, object: nil, queue: .main) { [weak self] _ in
            Task { @MainActor in self?.reload() }
        }
    }

    func reload() { load() }

    /// 本地黑名单空态判定（复用 BlockedListScreenPolicy 的本地 Tab 空态规则）
    var showsEmptyState: Bool {
        resolveBlockedListEmptyState(tab: .local, localCount: items.count, remoteCount: 0, loading: false)
    }

    func isBlocked(_ mid: Int?) -> Bool {
        guard let mid, mid > 0 else { return false }
        return items.contains { $0.mid == mid }
    }

    func add(mid: Int, name: String, face: String? = nil) {
        guard mid > 0, !isBlocked(mid) else { return }
        let title = name.trimmingCharacters(in: .whitespacesAndNewlines)
        items.insert(BlockedUp(mid: mid, name: title.isEmpty ? "UID \(mid)" : title, face: face, date: Date()), at: 0)
        save()
    }

    func remove(mid: Int) {
        items.removeAll { $0.mid == mid }
        save()
    }

    func clear() {
        items.removeAll()
        save()
    }

    func exportJSON() -> String {
        let encoder = JSONEncoder()
        encoder.outputFormatting = [.prettyPrinted, .sortedKeys]
        if let data = try? encoder.encode(items), let text = String(data: data, encoding: .utf8) { return text }
        return "[]"
    }

    /// 支持导入导出的 JSON 或按行「UID 昵称」文本，返回新增数量
    func importText(_ text: String) -> Int {
        let trimmed = text.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmed.isEmpty else { return 0 }
        var incoming: [(Int, String, String?)] = []
        if let data = trimmed.data(using: .utf8), let list = try? JSONDecoder().decode([BlockedUp].self, from: data) {
            incoming = list.map { ($0.mid, $0.name, $0.face) }
        } else {
            for line in trimmed.split(whereSeparator: \.isNewline) {
                let lineText = String(line).trimmingCharacters(in: .whitespacesAndNewlines)
                guard !lineText.isEmpty else { continue }
                let parts = lineText.split(whereSeparator: { $0 == " " || $0 == "\t" || $0 == "," || $0 == "：" || $0 == ":" })
                guard let first = parts.first, let mid = Int(first), mid > 0 else { continue }
                let name = parts.dropFirst().joined(separator: " ")
                incoming.append((mid, name, nil))
            }
        }
        var added = 0
        for entry in incoming where entry.0 > 0 && !isBlocked(entry.0) {
            let title = entry.1.trimmingCharacters(in: .whitespacesAndNewlines)
            items.append(BlockedUp(mid: entry.0, name: title.isEmpty ? "UID \(entry.0)" : title, face: entry.2, date: Date()))
            added += 1
        }
        if added > 0 { save() }
        return added
    }

    private func load() {
        if let data = UserDefaults.standard.data(forKey: key),
           let saved = try? JSONDecoder().decode([BlockedUp].self, from: data) {
            items = saved
        }
    }

    private func save() {
        if let data = try? JSONEncoder().encode(items) {
            UserDefaults.standard.set(data, forKey: key)
        }
    }
}

struct BlockedListView: View {
    @ObservedObject private var store = BlockedUpStore.shared
    @State private var showImport = false
    @State private var showShare = false
    @State private var showClearConfirm = false
    @State private var importText = ""
    @State private var status: String?

    var body: some View {
        Group {
            if store.showsEmptyState {
                FeedStateView(message: "黑名单为空，可在视频详情页 UP 主处或此处导入名单", retry: nil)
            } else {
                List {
                    if let status { Text(status).font(.caption).foregroundStyle(BiliPalette.rose) }
                    ForEach(store.items) { up in
                        HStack(spacing: 10) {
                            AsyncImage(url: URL(string: up.face ?? "")) { phase in
                                if case .success(let img) = phase { img.resizable().scaledToFill() }
                                else { Image(systemName: "person.circle.fill").resizable().foregroundStyle(.secondary) }
                            }
                            .frame(width: 36, height: 36).clipShape(Circle())
                            VStack(alignment: .leading, spacing: 2) {
                                Text(up.name).font(.subheadline.weight(.semibold))
                                Text("UID \(up.mid)").font(.caption2).foregroundStyle(.secondary)
                            }
                            Spacer()
                            Button(role: .destructive) {
                                store.remove(mid: up.mid)
                                status = "已移除 \(up.name)"
                            } label: {
                                Image(systemName: "trash")
                            }
                            .buttonStyle(.borderless)
                        }
                    }
                }
                .listStyle(.plain)
            }
        }
        .navigationTitle("UP 主黑名单")
        .navigationBarTitleDisplayMode(.inline)
        .toolbar {
            ToolbarItem(placement: .topBarTrailing) {
                Menu {
                    Button { showImport = true } label: { Label("导入名单", systemImage: "square.and.arrow.down") }
                    Button { showShare = true } label: { Label("分享 / 导出 JSON", systemImage: "square.and.arrow.up") }
                    Button(role: .destructive) { showClearConfirm = true } label: { Label("清空全部", systemImage: "trash") }
                } label: { Image(systemName: "ellipsis.circle") }
            }
        }
        .sheet(isPresented: $showShare) {
            ShareSheet(items: [store.exportJSON()])
        }
        .sheet(isPresented: $showImport) {
            NavigationStack {
                Form {
                    Section("导入方式") {
                        Text("粘贴导出的 JSON 数组，或每行「UID 昵称」格式文本。")
                            .font(.caption).foregroundStyle(.secondary)
                        TextEditor(text: $importText).frame(minHeight: 180)
                    }
                    Section {
                        Button("导入") {
                            let added = store.importText(importText)
                            status = added > 0 ? "已导入 \(added) 位 UP 主" : "未识别到新的名单"
                            if added > 0 { importText = ""; showImport = false }
                        }
                    }
                }
                .navigationTitle("导入黑名单")
                .navigationBarTitleDisplayMode(.inline)
                .toolbar { ToolbarItem(placement: .topBarLeading) { Button("取消") { showImport = false } } }
            }
        }
        .alert("清空黑名单？", isPresented: $showClearConfirm) {
            Button("清空", role: .destructive) { store.clear(); status = "已清空黑名单" }
            Button("取消", role: .cancel) {}
        } message: {
            Text("清空后将不再过滤这些 UP 主的视频与评论。")
        }
    }
}
