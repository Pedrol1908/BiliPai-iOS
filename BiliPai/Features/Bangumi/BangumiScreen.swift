import SwiftUI

@MainActor
final class BangumiModel: ObservableObject {
    @Published private(set) var items: [BangumiItem] = []
    @Published private(set) var loading = false
    @Published private(set) var errorMessage: String?
    private let api: BiliAPI
    init(api: BiliAPI) { self.api = api }

    func load() async {
        loading = true
        errorMessage = nil
        do { items = try await api.bangumi() }
        catch { errorMessage = error.localizedDescription }
        loading = false
    }
}

struct BangumiScreen: View {
    let api: BiliAPI
    let vault: CredentialVault
    @StateObject private var model: BangumiModel

    init(api: BiliAPI, vault: CredentialVault) {
        self.api = api
        self.vault = vault
        _model = StateObject(wrappedValue: BangumiModel(api: api))
    }

    var body: some View {
        NavigationStack {
            ScrollView {
                if let error = model.errorMessage {
                    FeedStateView(message: error) { Task { await model.load() } }
                } else {
                    LazyVGrid(columns: [GridItem(.adaptive(minimum: 150), spacing: 14)], spacing: 20) {
                        ForEach(model.items) { item in
                            NavigationLink(value: item.id) {
                            VStack(alignment: .leading, spacing: 7) {
                                PosterImage(url: item.cover, ratio: 3 / 4, cornerRadius: 14)
                                Text(item.title ?? "").font(.subheadline.weight(.semibold)).lineLimit(2)
                                HStack(spacing: 6) {
                                    if let score = item.score?.value, score > 0 {
                                        PillTag(text: "\(score / 10)分", tint: BiliPalette.rose)
                                    }
                                    Text((item.styles ?? []).first ?? "番剧")
                                        .font(.caption2).foregroundStyle(.secondary)
                                }
                            }
                            }
                            .buttonStyle(.plain)
                        }
                    }
                    .padding(14)
                }
            }
            .navigationTitle("番剧")
            .refreshable { await model.load() }
            .task { if model.items.isEmpty { await model.load() } }
            .overlay { if model.loading { ProgressView().tint(BiliPalette.rose) } }
            .navigationDestination(for: Int.self) { seasonID in
                BangumiDetailScreen(seasonID: seasonID, api: api, vault: vault)
            }
        }
    }
}