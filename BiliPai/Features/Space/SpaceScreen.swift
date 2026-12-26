import SwiftUI

@MainActor
final class SpaceModel: ObservableObject {
    @Published private(set) var card: SpaceCard?
    @Published private(set) var videos: [FeedItem] = []
    @Published private(set) var loading = false
    @Published private(set) var errorMessage: String?
    private let api: BiliAPI
    let mid: Int
    init(api: BiliAPI, mid: Int) { self.api = api; self.mid = mid }

    func load() async {
        loading = true
        do {
            card = try await api.spaceCard(mid: mid).card
            videos = try await api.spaceVideos(mid: mid)
        } catch { errorMessage = error.localizedDescription }
        loading = false
    }
}

struct SpaceScreen: View {
    let mid: Int
    let api: BiliAPI
    let vault: CredentialVault
    @StateObject private var model: SpaceModel

    init(mid: Int, api: BiliAPI, vault: CredentialVault) {
        self.mid = mid
        self.api = api
        self.vault = vault
        _model = StateObject(wrappedValue: SpaceModel(api: api, mid: mid))
    }

    var body: some View {
        ScrollView {
            LazyVStack(spacing: 14) {
                if let card = model.card {
                    VStack(spacing: 10) {
                        AsyncImage(url: URL(string: card.face ?? "")) { phase in
                            if case .success(let img) = phase { img.resizable().scaledToFill() }
                            else { Circle().fill(BiliPalette.brandGradient) }
                        }
                        .frame(width: 72, height: 72)
                        .clipShape(Circle())
                        Text(card.name ?? "UP主").font(.title3.weight(.bold))
                        Text(card.sign ?? "").font(.caption).foregroundStyle(.secondary).multilineTextAlignment(.center)
                        HStack(spacing: 20) {
                            MetricText(symbol: "person.2", value: compactCount(card.fans?.value ?? 0))
                            MetricText(symbol: "person.badge.plus", value: compactCount(card.attention?.value ?? 0))
                        }
                    }
                    .padding(16)
                    .frame(maxWidth: .infinity)
                    .glassSurface(radius: 18)
                }
                HStack(spacing: 12) {
                    NavigationLink {
                        FollowListView(api: api, vault: vault, mid: mid, mode: 0)
                    } label: {
                        Text("关注 \(compactCount(model.card?.attention?.value ?? 0))").font(.caption.weight(.semibold))
                            .padding(.horizontal, 14).padding(.vertical, 8).glassSurface(radius: 12)
                    }
                    .buttonStyle(.plain)
                    NavigationLink {
                        FollowListView(api: api, vault: vault, mid: mid, mode: 1)
                    } label: {
                        Text("粉丝 \(compactCount(model.card?.fans?.value ?? 0))").font(.caption.weight(.semibold))
                            .padding(.horizontal, 14).padding(.vertical, 8).glassSurface(radius: 12)
                    }
                    .buttonStyle(.plain)
                    Spacer()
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
        .navigationTitle("个人空间")
        .navigationBarTitleDisplayMode(.inline)
        .refreshable { await model.load() }
        .task { await model.load() }
        .navigationDestination(for: String.self) { bvid in
            VideoDetailView(bvid: bvid, api: api, vault: vault)
        }
    }
}