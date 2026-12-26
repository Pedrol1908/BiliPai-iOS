import SwiftUI

@MainActor
final class SpaceModel: ObservableObject {
    @Published private(set) var card: SpaceCard?
    @Published private(set) var videos: [FeedItem] = []
    @Published private(set) var dynamics: [DynamicEntry] = []
    @Published private(set) var loading = false
    @Published private(set) var errorMessage: String?
    private let api: BiliAPI
    let mid: Int
    init(api: BiliAPI, mid: Int) { self.api = api; self.mid = mid }

    func load() async {
        loading = true
        errorMessage = nil
        do {
            card = try await api.spaceCard(mid: mid).card
            videos = try await api.spaceVideos(mid: mid)
            dynamics = (try? await api.dynamics(hostUID: mid)) ?? []
        } catch { errorMessage = error.localizedDescription }
        loading = false
    }
}

struct SpaceScreen: View {
    let mid: Int
    let api: BiliAPI
    let vault: CredentialVault
    @StateObject private var model: SpaceModel
    @State private var mode = 0

    init(mid: Int, api: BiliAPI, vault: CredentialVault) {
        self.mid = mid
        self.api = api
        self.vault = vault
        _model = StateObject(wrappedValue: SpaceModel(api: api, mid: mid))
    }

    var body: some View {
        ScrollView {
            LazyVStack(spacing: 14) {
                profileCard
                followRow
                Picker("空间内容", selection: $mode) {
                    Text("投稿 \(model.videos.count)").tag(0)
                    Text("动态 \(model.dynamics.count)").tag(1)
                }
                .pickerStyle(.segmented)
                if let error = model.errorMessage, model.videos.isEmpty {
                    FeedStateView(message: error) { Task { await model.load() } }
                } else if mode == 0 {
                    videoGrid
                } else {
                    dynamicList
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

    private var profileCard: some View {
        Group {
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
        }
    }

    private var followRow: some View {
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
    }

    private var videoGrid: some View {
        LazyVGrid(columns: [GridItem(.adaptive(minimum: 155), spacing: 12)], spacing: 16) {
            ForEach(model.videos) { item in
                NavigationLink(value: item.bvid ?? "") { VideoCard(item: item) }
                    .buttonStyle(.plain)
            }
        }
    }

    private var dynamicList: some View {
        VStack(alignment: .leading, spacing: 12) {
            if model.dynamics.isEmpty {
                Text("暂无公开动态").font(.footnote).foregroundStyle(.secondary).padding(.top, 20)
            } else {
                ForEach(model.dynamics) { entry in
                    let parsed = DynamicModel.parseCard(entry.card)
                    VStack(alignment: .leading, spacing: 8) {
                        HStack {
                            Text(entry.displayUser?.uname ?? model.card?.name ?? "UP主").font(.caption.weight(.semibold))
                            Spacer()
                            if let ts = entry.displayTimestamp?.value {
                                Text(Self.relativeTime(ts)).font(.caption2).foregroundStyle(.secondary)
                            }
                        }
                        if !parsed.text.isEmpty { Text(parsed.text).font(.footnote).lineLimit(5) }
                        if !parsed.images.isEmpty {
                            ScrollView(.horizontal, showsIndicators: false) {
                                HStack(spacing: 8) {
                                    ForEach(parsed.images.prefix(4), id: \.self) { url in
                                        PosterImage(url: url, ratio: 1, cornerRadius: 10).frame(width: 104)
                                    }
                                }
                            }
                        }
                    }
                    .padding(12)
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .glassSurface(radius: 14)
                }
            }
        }
    }

    private static func relativeTime(_ ts: Int) -> String {
        let delta = Int(Date().timeIntervalSince1970) - ts
        if delta < 60 { return "刚刚" }
        if delta < 3600 { return "\(delta / 60)分钟前" }
        if delta < 86400 { return "\(delta / 3600)小时前" }
        return "\(delta / 86400)天前"
    }
}