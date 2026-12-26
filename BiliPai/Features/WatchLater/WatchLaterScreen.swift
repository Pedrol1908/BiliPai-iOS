import SwiftUI

@MainActor
final class WatchLaterModel: ObservableObject {
    @Published private(set) var items: [FeedItem] = []
    @Published private(set) var loading = false
    @Published private(set) var errorMessage: String?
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
}

struct WatchLaterScreen: View {
    let api: BiliAPI
    let vault: CredentialVault
    @StateObject private var model: WatchLaterModel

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
                    ForEach(model.items) { item in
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
        .refreshable { await model.load() }
        .task { await model.load() }
        .navigationDestination(for: String.self) { bvid in
            VideoDetailView(bvid: bvid, api: api, vault: vault)
        }
    }
}