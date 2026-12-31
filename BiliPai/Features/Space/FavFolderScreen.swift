import SwiftUI

@MainActor
final class FavFolderModel: ObservableObject {
    @Published private(set) var items: [FeedItem] = []
    @Published private(set) var loading = false
    @Published private(set) var errorMessage: String?
    @Published private(set) var hasMore = true
    @Published private(set) var order = "mtime"
    private let api: BiliAPI
    private let folderID: Int
    private var page = 1

    init(api: BiliAPI, folderID: Int) { self.api = api; self.folderID = folderID }

    func reload() async {
        page = 1
        hasMore = true
        loading = true
        errorMessage = nil
        do {
            let result = try await api.favoriteMedias(folderID: folderID, page: 1, order: order)
            items = result.items
            hasMore = result.hasMore
        } catch { errorMessage = error.localizedDescription }
        loading = false
    }

    func loadMore() async {
        guard !loading, hasMore else { return }
        loading = true
        page += 1
        do {
            let result = try await api.favoriteMedias(folderID: folderID, page: page, order: order)
            items.append(contentsOf: result.items)
            hasMore = result.hasMore
        } catch { errorMessage = error.localizedDescription }
        loading = false
    }

    /// 切换收藏夹内容排序（最近收藏/最多播放/最近投稿）
    func selectOrder(_ newOrder: String) async {
        guard newOrder != order else { return }
        order = newOrder
        await reload()
    }

    /// 取消收藏单个视频（上游 batchDelFavResource）
    func removeItem(_ item: FeedItem) async {
        guard let aid = item.aid?.value else { return }
        do {
            _ = try await api.removeFavoriteResources(folderID: folderID, aid: aid)
            items.removeAll { $0.id == item.id }
        } catch {
            errorMessage = error.localizedDescription
        }
    }

    /// 清理失效收藏（上游 cleanInvalidFavResource）
    func loadFolders(uid: Int) async -> [FavoriteFolder] {
        ((try? await api.favorites(uid: uid)) ?? []).filter { $0.id != folderID }
    }

    func moveItem(_ item: FeedItem, to targetFolderID: Int, mid: Int) async -> Bool {
        guard let aid = item.aid?.value else { return false }
        do {
            _ = try await api.moveFavoriteResources(sourceMediaID: folderID, targetMediaID: targetFolderID, mid: mid, resources: "\(aid):2")
            items.removeAll { $0.id == item.id }
            return true
        } catch {
            errorMessage = error.localizedDescription
            return false
        }
    }

    func copyItem(_ item: FeedItem, to targetFolderID: Int, mid: Int) async -> Bool {
        guard let aid = item.aid?.value else { return false }
        do {
            _ = try await api.copyFavoriteResources(sourceMediaID: folderID, targetMediaID: targetFolderID, mid: mid, resources: "\(aid):2")
            return true
        } catch {
            errorMessage = error.localizedDescription
            return false
        }
    }

    private func batchResources(_ targets: [FeedItem]) -> String {
        targets.compactMap { $0.aid?.value }.map { "\($0):2" }.joined(separator: ",")
    }

    /// 批量取消收藏，返回成功移除数量
    func removeItems(_ targets: [FeedItem]) async -> Int {
        let resources = batchResources(targets)
        guard !resources.isEmpty else { return 0 }
        do {
            _ = try await api.removeFavoriteResources(folderID: folderID, resources: resources)
            let ids = Set(targets.map { $0.id })
            items.removeAll { ids.contains($0.id) }
            return ids.count
        } catch {
            errorMessage = error.localizedDescription
            return 0
        }
    }

    /// 批量移动到其他收藏夹，返回成功数量
    func moveItems(_ targets: [FeedItem], to targetFolderID: Int, mid: Int) async -> Int {
        let resources = batchResources(targets)
        guard !resources.isEmpty else { return 0 }
        do {
            _ = try await api.moveFavoriteResources(sourceMediaID: folderID, targetMediaID: targetFolderID, mid: mid, resources: resources)
            let ids = Set(targets.map { $0.id })
            items.removeAll { ids.contains($0.id) }
            return ids.count
        } catch {
            errorMessage = error.localizedDescription
            return 0
        }
    }

    /// 批量复制到其他收藏夹，返回成功数量
    func copyItems(_ targets: [FeedItem], to targetFolderID: Int, mid: Int) async -> Int {
        let resources = batchResources(targets)
        guard !resources.isEmpty else { return 0 }
        do {
            _ = try await api.copyFavoriteResources(sourceMediaID: folderID, targetMediaID: targetFolderID, mid: mid, resources: resources)
            return targets.count
        } catch {
            errorMessage = error.localizedDescription
            return 0
        }
    }

    func cleanInvalid() async {
        do {
            _ = try await api.cleanInvalidFavoriteResources(folderID: folderID)
            await reload()
        } catch {
            errorMessage = error.localizedDescription
        }
    }
}

struct FavFolderScreen: View {
    let folder: FavoriteFolder
    let api: BiliAPI
    let vault: CredentialVault
    @StateObject private var model: FavFolderModel
    @State private var batchHint: String?
    @State private var moveItem: FeedItem?
    @State private var moveIsCopy = false
    @State private var targetFolders: [FavoriteFolder] = []
    @State private var query = ""
    @State private var selecting = false
    @State private var selectedIDs: Set<String> = []
    @State private var showBatchTarget = false
    @State private var batchMoveIsCopy = false
    @State private var showBatchRemoveConfirm = false

    private var selectedItems: [FeedItem] { filteredItems.filter { selectedIDs.contains($0.id) } }

    private var filteredItems: [FeedItem] {
        let q = query.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !q.isEmpty else { return model.items }
        return model.items.filter { item in
            (item.title ?? "").localizedCaseInsensitiveContains(q)
                || (item.owner?.name ?? "").localizedCaseInsensitiveContains(q)
        }
    }

    init(folder: FavoriteFolder, api: BiliAPI, vault: CredentialVault) {
        self.folder = folder
        self.api = api
        self.vault = vault
        _model = StateObject(wrappedValue: FavFolderModel(api: api, folderID: folder.fid?.value ?? 0))
    }

    var body: some View {
        ScrollView {
            LazyVStack(spacing: 14) {
                if let error = model.errorMessage, model.items.isEmpty {
                    FeedStateView(message: error) { Task { await model.reload() } }
                } else if model.items.isEmpty && !model.loading {
                    FeedStateView(message: "收藏夹是空的", retry: nil)
                } else {
                    LazyVGrid(columns: [GridItem(.adaptive(minimum: 155), spacing: 12)], spacing: 16) {
                        ForEach(filteredItems) { item in
                            if selecting {
                                Button {
                                    if selectedIDs.contains(item.id) { selectedIDs.remove(item.id) } else { selectedIDs.insert(item.id) }
                                } label: {
                                    VideoCard(item: item)
                                        .overlay(alignment: .topTrailing) {
                                            Image(systemName: selectedIDs.contains(item.id) ? "checkmark.circle.fill" : "circle")
                                                .font(.title3)
                                                .foregroundStyle(selectedIDs.contains(item.id) ? BiliPalette.rose : .white)
                                                .padding(6)
                                        }
                                        .overlay {
                                            RoundedRectangle(cornerRadius: 12, style: .continuous)
                                                .stroke(selectedIDs.contains(item.id) ? BiliPalette.rose : Color.clear, lineWidth: 2)
                                        }
                                }
                                .buttonStyle(.plain)
                            } else {
                                NavigationLink(value: item.bvid ?? "") { VideoCard(item: item) }
                                    .buttonStyle(.plain)
                                    .task { if item.bvid == model.items.last?.bvid { await model.loadMore() } }
                                    .contextMenu {
                                        Button {
                                            moveItem = item
                                            moveIsCopy = false
                                        } label: {
                                            Label("移动到其他收藏夹", systemImage: "folder")
                                        }
                                        Button {
                                            moveItem = item
                                            moveIsCopy = true
                                        } label: {
                                            Label("复制到其他收藏夹", systemImage: "doc.on.doc")
                                        }
                                        Button(role: .destructive) {
                                            Task { await model.removeItem(item) }
                                        } label: {
                                            Label("取消收藏", systemImage: "heart.slash")
                                        }
                                    }
                            }
                        }
                    }
                }
            }
            .padding(14)
        }
        .navigationTitle(folder.title ?? "收藏夹")
        .navigationBarTitleDisplayMode(.inline)
        .searchable(text: $query, prompt: "搜索收藏夹内容")
        .refreshable { await model.reload() }
        .task { if model.items.isEmpty { await model.reload() } }
        .overlay { if model.loading && model.items.isEmpty { ProgressView().tint(BiliPalette.rose) } }
        .navigationDestination(for: String.self) { bvid in
            VideoDetailView(bvid: bvid, api: api, vault: vault)
        }
        .toolbar {
            if selecting {
                ToolbarItem(placement: .topBarLeading) {
                    Button("完成") { selecting = false; selectedIDs.removeAll() }
                }
            }
            ToolbarItem(placement: .topBarTrailing) {
                Menu {
                    Button {
                        selecting.toggle()
                        selectedIDs.removeAll()
                    } label: {
                        Label(selecting ? "退出多选" : "多选管理", systemImage: selecting ? "checkmark.circle" : "checklist")
                    }
                    Section("排序") {
                        Button { Task { await model.selectOrder("mtime") } } label: { Label("最近收藏", systemImage: model.order == "mtime" ? "checkmark" : "clock") }
                        Button { Task { await model.selectOrder("view") } } label: { Label("最多播放", systemImage: model.order == "view" ? "checkmark" : "play.circle") }
                        Button { Task { await model.selectOrder("pubtime") } } label: { Label("最近投稿", systemImage: model.order == "pubtime" ? "checkmark" : "calendar") }
                    }
                    Button {
                        Task {
                            await model.cleanInvalid()
                            batchHint = "已清理失效收藏"
                        }
                    } label: {
                        Label("清理失效收藏", systemImage: "trash.slash")
                    }
                    Button {
                        Task {
                            guard let manager = DownloadManager.shared else { return }
                            let count = await manager.batchEnqueue(model.items, quality: 64, limit: 20)
                            batchHint = count > 0 ? "已加入离线队列 \(count) 个" : "没有可缓存的视频"
                        }
                    } label: {
                        Label("批量缓存", systemImage: "arrow.down.to.line")
                    }
                } label: {
                    Image(systemName: "ellipsis.circle")
                }
                .disabled(model.items.isEmpty)
            }
        }
        .sheet(isPresented: $showBatchTarget) {
            NavigationStack {
                List(targetFolders) { folder in
                    Button {
                        guard let mid = vault.profile?.mid else { return }
                        let targets = selectedItems
                        guard !targets.isEmpty else { return }
                        Task {
                            let count = batchMoveIsCopy
                                ? await model.copyItems(targets, to: folder.id, mid: mid)
                                : await model.moveItems(targets, to: folder.id, mid: mid)
                            if count > 0 {
                                batchHint = batchMoveIsCopy ? "已复制 \(count) 个到「\(folder.title ?? "收藏夹")」" : "已移动 \(count) 个到「\(folder.title ?? "收藏夹")」"
                                selectedIDs.removeAll()
                                selecting = false
                            }
                            showBatchTarget = false
                        }
                    } label: {
                        HStack {
                            Image(systemName: "folder.fill").foregroundStyle(BiliPalette.rose)
                            Text(folder.title ?? "收藏夹")
                            Spacer()
                            Text("\(folder.mediaCount?.value ?? 0)").font(.caption).foregroundStyle(.secondary)
                        }
                    }
                    .buttonStyle(.plain)
                }
                .overlay { if targetFolders.isEmpty { Text("暂无其他收藏夹").font(.footnote).foregroundStyle(.secondary) } }
                .navigationTitle(batchMoveIsCopy ? "批量复制到收藏夹" : "批量移动到收藏夹")
                .navigationBarTitleDisplayMode(.inline)
                .toolbar { ToolbarItem(placement: .topBarTrailing) { Button("取消") { showBatchTarget = false } } }
                .task {
                    if targetFolders.isEmpty, let mid = vault.profile?.mid {
                        targetFolders = await model.loadFolders(uid: mid)
                    }
                }
            }
        }
        .alert("取消收藏 \(selectedIDs.count) 个视频？", isPresented: $showBatchRemoveConfirm) {
            Button("取消收藏", role: .destructive) {
                let targets = selectedItems
                Task {
                    let count = await model.removeItems(targets)
                    if count > 0 {
                        batchHint = "已取消收藏 \(count) 个视频"
                        selectedIDs.removeAll()
                    }
                }
            }
            Button("取消", role: .cancel) {}
        }
        .sheet(item: $moveItem) { item in
            NavigationStack {
                List(targetFolders) { folder in
                    Button {
                        guard let mid = vault.profile?.mid else { return }
                        Task {
                            let ok = moveIsCopy
                                ? await model.copyItem(item, to: folder.id, mid: mid)
                                : await model.moveItem(item, to: folder.id, mid: mid)
                            if ok { batchHint = moveIsCopy ? "已复制到「\(folder.title ?? "收藏夹")」" : "已移动到「\(folder.title ?? "收藏夹")」" }
                            moveItem = nil
                        }
                    } label: {
                        HStack {
                            Image(systemName: "folder.fill").foregroundStyle(BiliPalette.rose)
                            Text(folder.title ?? "收藏夹")
                            Spacer()
                            Text("\(folder.mediaCount?.value ?? 0)").font(.caption).foregroundStyle(.secondary)
                        }
                    }
                    .buttonStyle(.plain)
                }
                .overlay { if targetFolders.isEmpty { Text("暂无其他收藏夹").font(.footnote).foregroundStyle(.secondary) } }
                .navigationTitle(moveIsCopy ? "复制到收藏夹" : "移动到收藏夹")
                .navigationBarTitleDisplayMode(.inline)
                .toolbar { ToolbarItem(placement: .topBarTrailing) { Button("取消") { moveItem = nil } } }
                .task {
                    if targetFolders.isEmpty, let mid = vault.profile?.mid {
                        targetFolders = await model.loadFolders(uid: mid)
                    }
                }
            }
        }
        .overlay(alignment: .bottom) {
            VStack(spacing: 8) {
                if selecting && !filteredItems.isEmpty {
                    HStack(spacing: 12) {
                        Text("已选 \(selectedIDs.count)").font(.caption.weight(.semibold))
                        Button("全选") { selectedIDs = Set(filteredItems.map { $0.id }) }
                        Button("取消收藏") { if !selectedIDs.isEmpty { showBatchRemoveConfirm = true } }.disabled(selectedIDs.isEmpty)
                        Button("移动") { batchMoveIsCopy = false; showBatchTarget = true }.disabled(selectedIDs.isEmpty)
                        Button("复制") { batchMoveIsCopy = true; showBatchTarget = true }.disabled(selectedIDs.isEmpty)
                    }
                    .font(.caption.weight(.semibold))
                    .padding(.horizontal, 14).padding(.vertical, 9)
                    .background(.ultraThinMaterial, in: Capsule())
                }
                if let batchHint {
                    Text(batchHint)
                        .font(.caption.weight(.semibold))
                        .padding(.horizontal, 14).padding(.vertical, 8)
                        .background(.ultraThinMaterial, in: Capsule())
                }
            }
            .padding(.bottom, 16)
        }
    }
}