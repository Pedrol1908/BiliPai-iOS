import SwiftUI

@MainActor
final class WatchLaterModel: ObservableObject {
    @Published private(set) var items: [FeedItem] = []
    @Published private(set) var loading = false
    @Published private(set) var errorMessage: String?
    @Published private(set) var actionHint: String?
    private let api: BiliAPI
    private let vault: CredentialVault
    init(api: BiliAPI, vault: CredentialVault) { self.api = api; self.vault = vault }

    func load() async {
        guard vault.isLoggedIn else { return }
        loading = true
        do { items = try await api.watchLaterList() }
        catch { errorMessage = error.localizedDescription }
        loading = false
    }

    func remove(_ bvid: String) async {
        do {
            _ = try await api.watchLaterRemove(bvid: bvid)
            items.removeAll { $0.bvid == bvid }
        } catch { errorMessage = error.localizedDescription }
    }

    /// 批量缓存稍后再看（复用 DownloadManager.batchEnqueue）
    func batchCache() async {
        guard let manager = DownloadManager.shared else { return }
        let count = await manager.batchEnqueue(items, quality: 64, limit: 20)
        actionHint = count > 0 ? "已加入离线队列 \(count) 个" : "没有可缓存的视频"
    }

    /// 清空稍后再看（上游 clearWatchLater）
    func clearAll() async {
        do {
            _ = try await api.watchLaterClear()
            items = []
            actionHint = "已清空稍后再看"
        } catch { errorMessage = error.localizedDescription }
    }
}

struct WatchLaterScreen: View {
    let api: BiliAPI
    let vault: CredentialVault
    @StateObject private var model: WatchLaterModel
    @State private var showClearConfirm = false
    @State private var showListen = false
    @State private var query = ""

    private var filteredItems: [FeedItem] {
        let q = query.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !q.isEmpty else { return model.items }
        return model.items.filter { item in
            (item.title ?? "").localizedCaseInsensitiveContains(q)
                || (item.owner?.name ?? "").localizedCaseInsensitiveContains(q)
        }
    }

    init(api: BiliAPI, vault: CredentialVault) {
        self.api = api
        self.vault = vault
        _model = StateObject(wrappedValue: WatchLaterModel(api: api, vault: vault))
    }

    var body: some View {
        ScrollView {
            LazyVStack(spacing: 12) {
                if !vault.isLoggedIn {
                    FeedStateView(message: "登录后查看稍后再看", retry: nil)
                } else if let error = model.errorMessage, model.items.isEmpty {
                    FeedStateView(message: error) { Task { await model.load() } }
                } else {
                    ForEach(filteredItems) { item in
                        HStack(spacing: 10) {
                            NavigationLink(value: item.bvid ?? "") {
                                PosterImage(url: item.pic, ratio: 16 / 9, cornerRadius: 8).frame(width: 110)
                            }
                            .buttonStyle(.plain)
                            VStack(alignment: .leading, spacing: 5) {
                                NavigationLink(value: item.bvid ?? "") {
                                    Text(item.title ?? "").font(.subheadline.weight(.medium)).lineLimit(2)
                                }
                                Text(item.owner?.name ?? "UP主").font(.caption).foregroundStyle(.secondary)
                            }
                            Spacer()
                            Button {
                                if let bvid = item.bvid { Task { await model.remove(bvid) } }
                            } label: {
                                Image(systemName: "trash").foregroundStyle(.secondary)
                            }
                            .buttonStyle(.plain)
                        }
                        .padding(10)
                        .glassSurface(radius: 14)
                    }
                }
            }
            .padding(14)
        }
        .navigationTitle("稍后再看")
        .searchable(text: $query, prompt: "搜索稍后再看")
        .refreshable { await model.load() }
        .task { await model.load() }
        .navigationDestination(for: String.self) { bvid in
            VideoDetailView(bvid: bvid, api: api, vault: vault)
        }
        .toolbar {
            ToolbarItem(placement: .topBarTrailing) {
                Menu {
                    Button { showListen = true } label: {
                        Label("听视频播放全部", systemImage: "headphones")
                    }
                    .disabled(model.items.isEmpty)
                    Button { Task { await model.batchCache() } } label: {
                        Label("批量缓存", systemImage: "arrow.down.to.line")
                    }
                    .disabled(model.items.isEmpty)
                    Button(role: .destructive) { showClearConfirm = true } label: {
                        Label("清空稍后再看", systemImage: "trash")
                    }
                    .disabled(model.items.isEmpty)
                } label: {
                    Image(systemName: "ellipsis.circle")
                }
            }
        }
        .alert("清空稍后再看？", isPresented: $showClearConfirm) {
            Button("清空", role: .destructive) { Task { await model.clearAll() } }
            Button("取消", role: .cancel) {}
        } message: {
            Text("将移除全部稍后再看视频。")
        }
        .fullScreenCover(isPresented: $showListen) {
            ListenVideoMode(api: api, vault: vault, queue: model.items)
        }
        .overlay(alignment: .bottom) {
            if let hint = model.actionHint {
                Text(hint)
                    .font(.caption.weight(.semibold))
                    .padding(.horizontal, 14).padding(.vertical, 8)
                    .background(.ultraThinMaterial, in: Capsule())
                    .padding(.bottom, 16)
            }
        }
    }
}