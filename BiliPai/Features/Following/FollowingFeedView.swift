import SwiftUI

@MainActor
final class FollowingFeedModel: ObservableObject {
    @Published private(set) var items: [FeedItem] = []
    @Published private(set) var loading = false
    @Published private(set) var errorMessage: String?
    private let api: BiliAPI
    private let vault: CredentialVault
    private var page = 1

    init(api: BiliAPI, vault: CredentialVault) { self.api = api; self.vault = vault }

    func reload() async {
        guard vault.isLoggedIn else { return }
        page = 1
        loading = true
        errorMessage = nil
        do { items = AppearanceSettings.shared.filterStore.apply(to: try await api.followingFeed(page: 1)) }
        catch { errorMessage = error.localizedDescription }
        loading = false
    }

    func loadMore() async {
        guard !loading, vault.isLoggedIn else { return }
        loading = true
        page += 1
        do {
            let more = AppearanceSettings.shared.filterStore.apply(to: try await api.followingFeed(page: page))
            let existing = Set(items.compactMap { $0.bvid })
            items.append(contentsOf: more.filter { !existing.contains($0.bvid ?? "") })
        } catch { errorMessage = error.localizedDescription }
        loading = false
    }
}

struct FollowingFeedView: View {
    let api: BiliAPI
    let vault: CredentialVault
    @StateObject private var model: FollowingFeedModel

    init(api: BiliAPI, vault: CredentialVault) {
        self.api = api
        self.vault = vault
        _model = StateObject(wrappedValue: FollowingFeedModel(api: api, vault: vault))
    }

    var body: some View {
        ScrollView {
            LazyVStack(spacing: 14) {
                if !vault.isLoggedIn {
                    FeedStateView(message: "登录后查看关注 UP 主的最新动态", retry: nil)
                } else if let error = model.errorMessage, model.items.isEmpty {
                    FeedStateView(message: error) { Task { await model.reload() } }
                } else {
                    LazyVGrid(columns: [GridItem(.adaptive(minimum: 155), spacing: 12)], spacing: 16) {
                        ForEach(model.items) { item in
                            NavigationLink(value: item.bvid ?? "") { VideoCard(item: item) }
                                .buttonStyle(.plain)
                                .task { if item.bvid == model.items.last?.bvid { await model.loadMore() } }
                        }
                    }
                }
            }
            .padding(14)
        }
        .refreshable { await model.reload() }
        .task { if model.items.isEmpty { await model.reload() } }
        .overlay { if model.loading && model.items.isEmpty { ProgressView().tint(BiliPalette.rose) } }
        .navigationDestination(for: String.self) { bvid in
            VideoDetailView(bvid: bvid, api: api, vault: vault)
        }
    }
}