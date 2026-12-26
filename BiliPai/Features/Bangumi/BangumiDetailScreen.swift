import SwiftUI

@MainActor
final class BangumiDetailModel: ObservableObject {
    @Published private(set) var detail: BangumiSeasonDetail?
    @Published private(set) var following = false
    @Published private(set) var loading = false
    @Published var feedback: String?
    private let api: BiliAPI
    private let vault: CredentialVault
    let seasonID: Int

    init(api: BiliAPI, vault: CredentialVault, seasonID: Int) {
        self.api = api
        self.vault = vault
        self.seasonID = seasonID
    }

    func load() async {
        loading = true
        do {
            let d = try await api.bangumiSeason(seasonID: seasonID)
            detail = d
            following = (d.is_follow?.value ?? 0) > 0
        } catch { feedback = error.localizedDescription }
        loading = false
    }

    func toggleFollow() async {
        guard vault.isLoggedIn else { feedback = "请先登录"; return }
        do {
            _ = try await api.followBangumi(seasonID: seasonID, follow: !following)
            following.toggle()
            feedback = following ? "已追番" : "已取消追番"
        } catch { feedback = error.localizedDescription }
    }
}

struct BangumiDetailScreen: View {
    let seasonID: Int
    let api: BiliAPI
    let vault: CredentialVault
    @StateObject private var model: BangumiDetailModel

    init(seasonID: Int, api: BiliAPI, vault: CredentialVault) {
        self.seasonID = seasonID
        self.api = api
        self.vault = vault
        _model = StateObject(wrappedValue: BangumiDetailModel(api: api, vault: vault, seasonID: seasonID))
    }

    var body: some View {
        ScrollView {
            if model.loading && model.detail == nil {
                ProgressView().padding(.top, 60)
            } else if let detail = model.detail {
                LazyVStack(alignment: .leading, spacing: 14) {
                    HStack(alignment: .top, spacing: 12) {
                        PosterImage(url: detail.cover, ratio: 3 / 4, cornerRadius: 12).frame(width: 110)
                        VStack(alignment: .leading, spacing: 8) {
                            Text(detail.title ?? "").font(.headline).lineLimit(3)
                            if let score = detail.rating?.score?.value, score > 0 {
                                PillTag(text: "\(score / 10) 分", tint: BiliPalette.rose)
                            }
                            Text(detail.evaluate ?? "").font(.caption).foregroundStyle(.secondary).lineLimit(4)
                            Button(model.following ? "已追番" : "追番") {
                                Task { await model.toggleFollow() }
                            }
                            .buttonStyle(.borderedProminent)
                            .tint(model.following ? .secondary : BiliPalette.rose)
                            if let feedback = model.feedback { Text(feedback).font(.caption2).foregroundStyle(BiliPalette.sky) }
                        }
                    }
                    if let episodes = detail.episodes, !episodes.isEmpty {
                        Text("选集 · \(episodes.count)").font(.subheadline.weight(.bold))
                        LazyVGrid(columns: [GridItem(.adaptive(minimum: 70), spacing: 8)], spacing: 8) {
                            ForEach(episodes) { ep in
                                Button(ep.title ?? "P\(ep.id)") { }
                                    .font(.caption)
                                    .padding(.vertical, 8)
                                    .frame(maxWidth: .infinity)
                                    .background(.ultraThinMaterial, in: RoundedRectangle(cornerRadius: 8))
                                    .buttonStyle(.plain)
                            }
                        }
                    }
                }
                .padding(14)
            } else {
                FeedStateView(message: model.feedback ?? "加载失败") { Task { await model.load() } }
            }
        }
        .navigationTitle("番剧详情")
        .navigationBarTitleDisplayMode(.inline)
        .task { await model.load() }
    }
}