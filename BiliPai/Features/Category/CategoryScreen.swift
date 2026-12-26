import SwiftUI

@MainActor
final class CategoryModel: ObservableObject {
    @Published var partition: VideoPartition = VideoPartition.all[0]
    @Published private(set) var videos: [FeedItem] = []
    @Published private(set) var loading = false
    @Published private(set) var errorMessage: String?
    private let api: BiliAPI

    init(api: BiliAPI) { self.api = api }

    func select(_ partition: VideoPartition) async {
        self.partition = partition
        await load()
    }

    func load() async {
        loading = true
        errorMessage = nil
        do { videos = AppearanceSettings.shared.filterStore.apply(to: try await api.regionVideos(rid: partition.id)) }
        catch { errorMessage = error.localizedDescription }
        loading = false
    }
}

struct CategoryScreen: View {
    let api: BiliAPI
    let vault: CredentialVault
    @StateObject private var model: CategoryModel

    init(api: BiliAPI, vault: CredentialVault) {
        self.api = api
        self.vault = vault
        _model = StateObject(wrappedValue: CategoryModel(api: api))
    }

    var body: some View {
        NavigationStack {
            ScrollView {
                LazyVStack(spacing: 14) {
                    ScrollView(.horizontal, showsIndicators: false) {
                        HStack(spacing: 8) {
                            ForEach(VideoPartition.all) { part in
                                Button {
                                    Task { await model.select(part) }
                                } label: {
                                    HStack(spacing: 5) {
                                        Image(systemName: part.icon).font(.caption2)
                                        Text(part.name).font(.caption.weight(.semibold))
                                    }
                                    .foregroundStyle(model.partition.id == part.id ? .white : .primary)
                                    .padding(.horizontal, 12).padding(.vertical, 7)
                                    .background {
                                        if model.partition.id == part.id { Capsule().fill(BiliPalette.rose) }
                                        else { Capsule().fill(.ultraThinMaterial) }
                                    }
                                }
                                .buttonStyle(.plain)
                            }
                        }
                    }
                    if let error = model.errorMessage {
                        FeedStateView(message: error) { Task { await model.load() } }
                    } else {
                        LazyVGrid(columns: [GridItem(.adaptive(minimum: 155), spacing: 12)], spacing: 16) {
                            ForEach(model.videos) { item in
                                NavigationLink(value: item.bvid ?? "") { VideoCard(item: item) }
                                    .buttonStyle(.plain)
                            }
                        }
                    }
                }
                .padding(14)
            }
            .navigationTitle("频道 · \(model.partition.name)")
            .refreshable { await model.load() }
            .task { if model.videos.isEmpty { await model.load() } }
            .overlay { if model.loading { ProgressView().tint(BiliPalette.rose) } }
            .navigationDestination(for: String.self) { bvid in
                VideoDetailView(bvid: bvid, api: api, vault: vault)
            }
        }
    }
}