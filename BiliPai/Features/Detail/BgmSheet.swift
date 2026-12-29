import SwiftUI

@MainActor
final class BgmDetailModel: ObservableObject {
    @Published private(set) var detail: BgmDetailData?
    @Published private(set) var recommends: [BgmRecommendVideo] = []
    @Published private(set) var loading = false
    @Published private(set) var errorMessage: String?
    @Published private(set) var wishing = false
    @Published private(set) var wishMessage: String?
    @Published private(set) var wished = false
    private let api: BiliAPI
    private let vault: CredentialVault
    let musicId: String
    let aid: Int
    let cid: Int

    init(api: BiliAPI, vault: CredentialVault, musicId: String, aid: Int, cid: Int) {
        self.api = api
        self.vault = vault
        self.musicId = musicId
        self.aid = aid
        self.cid = cid
    }

    func load() async {
        guard !loading else { return }
        loading = true
        errorMessage = nil
        do {
            let data = try await api.bgmDetail(musicId: musicId, aid: aid, cid: cid)
            detail = data
            wished = data.wishListen?.value ?? false
            recommends = (try? await api.allBgmRecommendVideos(musicId: musicId)) ?? []
        } catch {
            errorMessage = error.localizedDescription
        }
        loading = false
    }

    func toggleWish() async {
        guard !wishing else { return }
        guard vault.isLoggedIn else { wishMessage = "请先登录后再添加想听"; return }
        wishing = true
        wishMessage = nil
        let target = wished ? 0 : 1
        do {
            _ = try await api.updateBgmWish(musicId: musicId, state: target)
            wished = target == 1
            wishMessage = wished ? "已加入想听" : "已取消想听"
        } catch {
            wishMessage = error.localizedDescription
        }
        wishing = false
    }
}

/// 背景音乐详情（适配上游 ViewGrpcRepository.getBgmDetail / getBgmRecommendVideos / updateBgmWish）
struct BgmDetailSheet: View {
    let musicId: String
    let title: String
    let aid: Int
    let cid: Int
    let api: BiliAPI
    let vault: CredentialVault
    @StateObject private var model: BgmDetailModel
    @Environment(\.dismiss) private var dismiss

    init(musicId: String, title: String, aid: Int, cid: Int, api: BiliAPI, vault: CredentialVault) {
        self.musicId = musicId
        self.title = title
        self.aid = aid
        self.cid = cid
        self.api = api
        self.vault = vault
        _model = StateObject(wrappedValue: BgmDetailModel(api: api, vault: vault, musicId: musicId, aid: aid, cid: cid))
    }

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 16) {
                    if model.loading && model.detail == nil {
                        ProgressView().tint(BiliPalette.rose).padding(.top, 60).frame(maxWidth: .infinity)
                    } else if let error = model.errorMessage, model.detail == nil {
                        FeedStateView(message: error) { Task { await model.load() } }
                    } else {
                        header
                        if !(model.detail?.artistsList ?? []).isEmpty { artistsRow }
                        wishButton
                        if let message = model.wishMessage {
                            Text(message).font(.footnote.weight(.semibold)).foregroundStyle(BiliPalette.rose)
                        }
                        if !model.recommends.isEmpty { recommendSection }
                    }
                }
                .padding(16)
            }
            .navigationTitle("背景音乐")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar { ToolbarItem(placement: .topBarTrailing) { Button("完成") { dismiss() } } }
            .task { if model.detail == nil { await model.load() } }
        }
    }

    private var header: some View {
        let detail = model.detail
        return VStack(alignment: .leading, spacing: 8) {
            Text(detail?.musicTitle?.isEmpty == false ? (detail?.musicTitle ?? title) : title)
                .font(.title3.weight(.bold))
            if let artist = detail?.originArtist, !artist.isEmpty {
                Text(artist).font(.subheadline).foregroundStyle(BiliPalette.rose)
            }
            if let album = detail?.album, !album.isEmpty {
                infoRow("专辑", album)
            }
            if let source = detail?.musicSource, !source.isEmpty {
                infoRow("来源", source)
            }
            if let publish = detail?.musicPublish, !publish.isEmpty {
                infoRow("发行时间", publish)
            }
            if let rank = detail?.musicRank, !rank.isEmpty {
                infoRow("音乐榜", rank)
            }
            if let recreation = detail?.recreationRank, !recreation.isEmpty {
                infoRow("二创榜", recreation)
            }
            HStack(spacing: 16) {
                if let pv = detail?.listenPv?.value { MetricText(symbol: "headphones", value: compactCount(pv)) }
                if let hot = detail?.musicHot?.value { MetricText(symbol: "flame", value: compactCount(hot)) }
                if let wish = detail?.wishCount?.value { MetricText(symbol: "heart", value: compactCount(wish)) }
            }
        }
    }

    private func infoRow(_ title: String, _ value: String) -> some View {
        HStack(alignment: .top, spacing: 8) {
            Text(title).font(.caption).foregroundStyle(.secondary).frame(width: 56, alignment: .leading)
            Text(value).font(.caption)
        }
    }

    private var artistsRow: some View {
        ScrollView(.horizontal, showsIndicators: false) {
            HStack(spacing: 12) {
                ForEach(Array((model.detail?.artistsList ?? []).enumerated()), id: \.offset) { _, artist in
                    HStack(spacing: 8) {
                        AsyncImage(url: URL(string: artist.face ?? "")) { phase in
                            if case .success(let img) = phase { img.resizable().scaledToFill() }
                            else { Circle().fill(BiliPalette.brandGradient) }
                        }
                        .frame(width: 36, height: 36)
                        .clipShape(Circle())
                        VStack(alignment: .leading, spacing: 2) {
                            Text(artist.name ?? "").font(.caption.weight(.semibold))
                            if let identity = artist.identity, !identity.isEmpty {
                                Text(identity).font(.caption2).foregroundStyle(.secondary)
                            }
                        }
                    }
                    .padding(8)
                    .glassSurface(radius: 12)
                }
            }
        }
    }

    private var wishButton: some View {
        Button { Task { await model.toggleWish() } } label: {
            HStack(spacing: 6) {
                if model.wishing { ProgressView().tint(.white) }
                Image(systemName: model.wished ? "heart.fill" : "heart")
                Text(model.wished ? "已想听" : "想听").font(.subheadline.weight(.semibold))
            }
            .padding(.horizontal, 16).padding(.vertical, 9)
            .foregroundStyle(model.wished ? .white : BiliPalette.rose)
            .background {
                if model.wished { Capsule().fill(BiliPalette.rose) }
                else { Capsule().stroke(BiliPalette.rose, lineWidth: 1) }
            }
        }
        .buttonStyle(.plain)
        .disabled(model.wishing)
    }

    private var recommendSection: some View {
        VStack(alignment: .leading, spacing: 10) {
            Text("使用了该音乐的视频").font(.subheadline.weight(.bold))
            ForEach(model.recommends) { item in
                if let bvid = item.bvid, !bvid.isEmpty {
                    NavigationLink {
                        VideoDetailView(bvid: bvid, api: api, vault: vault)
                    } label: {
                        HStack(spacing: 10) {
                            PosterImage(url: item.cover, ratio: 16 / 9, cornerRadius: 10).frame(width: 120)
                            VStack(alignment: .leading, spacing: 4) {
                                Text(item.title ?? "").font(.footnote.weight(.semibold)).lineLimit(2)
                                Text(item.upNickName ?? "").font(.caption2).foregroundStyle(.secondary).lineLimit(1)
                                HStack(spacing: 8) {
                                    if let play = item.play?.value { MetricText(symbol: "play", value: compactCount(play)) }
                                    if let d = item.duration?.value { Text(Self.durationText(d)).font(.caption2).foregroundStyle(.secondary) }
                                }
                            }
                            Spacer(minLength: 0)
                        }
                        .padding(8)
                        .glassSurface(radius: 12)
                    }
                    .buttonStyle(.plain)
                }
            }
        }
    }

    private static func durationText(_ seconds: Int) -> String {
        let total = max(0, seconds)
        if total >= 3600 { return String(format: "%d:%02d:%02d", total / 3600, (total % 3600) / 60, total % 60) }
        return String(format: "%d:%02d", total / 60, total % 60)
    }
}
