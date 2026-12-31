import SwiftUI

struct VideoDetailView: View {
    let bvid: String
    let api: BiliAPI
    let vault: CredentialVault
    @StateObject private var model: VideoDetailModel
    @State private var showPlayer = false
    @State private var expandedDesc = false
    @State private var actionHint: String?
    @State private var showSpace = false
    @State private var showSummary = false
    @State private var selectedBgm: BgmInfo?
    @ObservedObject private var displayPrefs = ContentDisplayPreferences.shared
    @State private var ownerFollowing = false
    @State private var ownerFollowLoading = false
    @ObservedObject private var blockedUps = BlockedUpStore.shared
    @State private var showListen = false

    init(bvid: String, api: BiliAPI, vault: CredentialVault) {
        self.bvid = bvid
        self.api = api
        self.vault = vault
        _model = StateObject(wrappedValue: VideoDetailModel(api: api, vault: vault))
    }

    var body: some View {
        ScrollView {
            if model.loading {
                ProgressView().padding(.top, 60)
            } else if let error = model.errorMessage {
                FeedStateView(message: error) { Task { await model.load(bvid: bvid) } }
            } else if let detail = model.detail {
                LazyVStack(alignment: .leading, spacing: 16) {
                    playerPoster(detail)
                    header(detail)
                    actionBar(detail)
                    if let aid = detail.aid?.value {
                        VideoActionsBar(api: api, vault: vault, bvid: bvid, aid: aid, title: detail.title ?? "", folders: model.folders, coverURL: detail.pic, authorName: detail.owner?.name, authorID: detail.owner?.mid?.value) {
                            Task { await model.reloadFolders() }
                        }
                    }
                    if let hint = actionHint { Text(hint).font(.caption).foregroundStyle(BiliPalette.sky) }
                    if let pages = detail.pages, pages.count > 1 { partSelector(pages) }
                    if let season = detail.ugcSeason, !(season.sections ?? []).isEmpty {
                        seasonSection(season)
                    }
                    if let desc = detail.desc, !desc.isEmpty { description(desc) }
                    if !model.tags.isEmpty { tagsSection }
                    if !model.bgmList.isEmpty { bgmSection }
                    if let aid = detail.aid?.value, aid > 0 {
                        if displayPrefs.showVideoNotes {
                            VideoNotesSection(api: api, aid: aid, bvid: detail.bvid ?? bvid, videoTitle: detail.title ?? "")
                        }
                        if displayPrefs.showComments {
                            CommentSection(api: api, vault: vault, aid: aid, contextTitle: detail.title ?? "")
                        }
                    }
                    if vault.showDetailRelatedVideos && !model.related.isEmpty { relatedGrid }
                }
                .padding(.horizontal, 14)
                .padding(.bottom, 28)
            }
        }
        .navigationTitle("视频详情")
        .navigationBarTitleDisplayMode(.inline)
        .task {
            await model.load(bvid: bvid)
            if vault.isLoggedIn, let mid = model.detail?.owner?.mid?.value, mid > 0 {
                ownerFollowing = (try? await api.relationFollowing(mid: mid)) ?? false
            }
        }
        .fullScreenCover(isPresented: $showPlayer) {
            VideoPlayerScreen(
                bvid: bvid,
                cid: model.selectedCID,
                aid: model.detail?.aid?.value ?? 0,
                title: model.detail?.title ?? "",
                api: api,
                vault: vault,
                pages: model.detail?.pages ?? [],
                upName: model.detail?.owner?.name ?? "",
                coverURL: model.detail?.pic
            )
        }
        .sheet(isPresented: $showSpace) {
            if let mid = model.detail?.owner?.mid?.value {
                NavigationStack {
                    SpaceScreen(mid: mid, api: api, vault: vault)
                }
            }
        }
        .sheet(isPresented: $showSummary) {
            AISummarySheet(api: api, bvid: bvid, cid: model.selectedCID,
                           upMid: model.detail?.owner?.mid?.value ?? 0,
                           aid: model.detail?.aid?.value ?? 0,
                           title: model.detail?.title ?? "")
        }
        .fullScreenCover(isPresented: $showListen) {
            if let detail = model.detail {
                ListenVideoMode(api: api, vault: vault, queue: [
                    FeedItem(
                        bvid: detail.bvid ?? bvid,
                        aid: detail.aid,
                        cid: FlexibleInt(detail.cid?.value ?? model.selectedCID),
                        title: detail.title,
                        pic: detail.pic,
                        desc: detail.desc,
                        duration: detail.duration,
                        pubdate: detail.pubdate,
                        owner: detail.owner,
                        stat: detail.stat
                    )
                ])
            }
        }
        .sheet(item: $selectedBgm) { bgm in
            BgmDetailSheet(
                musicId: bgm.musicId ?? "",
                title: bgm.musicTitle ?? "背景音乐",
                aid: model.detail?.aid?.value ?? 0,
                cid: model.selectedCID,
                api: api,
                vault: vault
            )
        }
    }

    private func toggleOwnerFollow(_ mid: Int) async {
        guard vault.isLoggedIn else { actionHint = "请先登录后关注 UP 主"; return }
        guard !ownerFollowLoading else { return }
        ownerFollowLoading = true
        do {
            _ = try await api.modifyRelation(fid: mid, follow: !ownerFollowing)
            ownerFollowing.toggle()
            HapticSettings.shared.followFeedback()
            actionHint = ownerFollowing ? "已关注 UP 主" : "已取消关注"
        } catch {
            actionHint = error.localizedDescription
        }
        ownerFollowLoading = false
    }

    private var tagsSection: some View {
        ScrollView(.horizontal, showsIndicators: false) {
            HStack(spacing: 8) {
                ForEach(model.tags) { tag in
                    if let name = tag.tagName, !name.isEmpty {
                        NavigationLink {
                            SearchScreen(api: api, vault: vault, initialKeyword: name)
                        } label: {
                            Text("#\(name)")
                                .font(.caption.weight(.semibold))
                                .foregroundStyle(BiliPalette.sky)
                                .padding(.horizontal, 10).padding(.vertical, 5)
                                .background(.ultraThinMaterial, in: Capsule())
                        }
                        .buttonStyle(.plain)
                    }
                }
            }
        }
    }

    private var bgmSection: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text("背景音乐").font(.subheadline.weight(.bold))
            ScrollView(.horizontal, showsIndicators: false) {
                HStack(spacing: 10) {
                    ForEach(model.bgmList) { bgm in
                        Button {
                            selectedBgm = bgm
                        } label: {
                            HStack(spacing: 8) {
                                PosterImage(url: bgm.resolvedCoverUrl, ratio: 1, cornerRadius: 8).frame(width: 44, height: 44)
                                VStack(alignment: .leading, spacing: 2) {
                                    Text((bgm.musicTitle?.isEmpty == false) ? (bgm.musicTitle ?? "背景音乐") : "背景音乐")
                                        .font(.caption.weight(.semibold)).lineLimit(1)
                                    if let actor = bgm.actor, !actor.isEmpty {
                                        Text(actor).font(.caption2).foregroundStyle(.secondary).lineLimit(1)
                                    }
                                }
                            }
                            .padding(8)
                            .glassSurface(radius: 12)
                        }
                        .buttonStyle(.plain)
                    }
                }
            }
        }
    }

    private func seasonSection(_ season: UgcSeason) -> some View {
        VStack(alignment: .leading, spacing: 10) {
            HStack(spacing: 6) {
                Image(systemName: "rectangle.stack.fill").foregroundStyle(BiliPalette.rose)
                Text("合集").font(.subheadline.weight(.bold))
                Text(season.title ?? "").font(.subheadline.weight(.semibold)).lineLimit(1)
                Spacer()
                if let count = season.epCount?.value, count > 0 {
                    Text("\(count) 集").font(.caption2).foregroundStyle(.secondary)
                }
            }
            if !season.displayIntro.isEmpty {
                Text(season.displayIntro).font(.caption2).foregroundStyle(.secondary).lineLimit(2)
            }
            ForEach(season.sections ?? []) { section in
                if let title = section.title, !title.isEmpty, (season.sections?.count ?? 0) > 1 {
                    Text(title).font(.caption.weight(.semibold)).foregroundStyle(.secondary)
                }
                VStack(spacing: 8) {
                    ForEach(section.episodes ?? []) { ep in
                        if let epBvid = ep.bvid, !epBvid.isEmpty {
                            NavigationLink {
                                VideoDetailView(bvid: epBvid, api: api, vault: vault)
                            } label: {
                                seasonEpisodeRow(ep, season: season)
                            }
                            .buttonStyle(.plain)
                        } else {
                            seasonEpisodeRow(ep, season: season)
                        }
                    }
                }
            }
        }
        .padding(12)
        .glassSurface(radius: 16)
    }

    private func seasonEpisodeRow(_ ep: UgcEpisode, season: UgcSeason) -> some View {
        let active = (ep.bvid ?? "") == bvid
        return HStack(spacing: 10) {
            PosterImage(url: ep.displayCover ?? season.cover, ratio: 16.0 / 9.0, cornerRadius: 8)
                .frame(width: 92)
            VStack(alignment: .leading, spacing: 4) {
                Text(ep.displayTitle)
                    .font(.caption.weight(active ? .bold : .medium))
                    .foregroundStyle(active ? BiliPalette.rose : .primary)
                    .lineLimit(2)
                HStack(spacing: 6) {
                    if let badge = ep.badge, !badge.isEmpty {
                        Text(badge).font(.caption2).foregroundStyle(BiliPalette.rose)
                    }
                    if let count = ep.pages?.count, count > 1 {
                        Text("\(count)P").font(.caption2).foregroundStyle(.secondary)
                    }
                    if let seconds = ep.durationSeconds, seconds > 0 {
                        Text(durationText(seconds)).font(.caption2.monospacedDigit()).foregroundStyle(.secondary)
                    }
                }
            }
            Spacer(minLength: 0)
            if active {
                Image(systemName: "play.circle.fill").foregroundStyle(BiliPalette.rose)
            }
        }
        .padding(8)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(active ? BiliPalette.rose.opacity(0.1) : Color.clear, in: RoundedRectangle(cornerRadius: 10))
    }

    private func durationText(_ seconds: Int) -> String {
        let total = max(0, seconds)
        if total >= 3600 { return String(format: "%d:%02d:%02d", total / 3600, (total % 3600) / 60, total % 60) }
        return String(format: "%d:%02d", total / 60, total % 60)
    }

    private func actionBar(_ detail: VideoDetail) -> some View {
        HStack(spacing: 12) {
            Button {
                Task {
                    do {
                        if model.inWatchLater {
                            _ = try await api.watchLaterRemove(bvid: bvid)
                            model.inWatchLater = false
                            actionHint = "已从稍后再看移除"
                        } else {
                            _ = try await api.watchLaterAdd(bvid: bvid)
                            model.inWatchLater = true
                            actionHint = "已加入稍后再看"
                        }
                    } catch { actionHint = error.localizedDescription }
                }
            } label: {
                Label(model.inWatchLater ? "已在稍后再看" : "稍后再看", systemImage: model.inWatchLater ? "clock.arrow.circlepath.circle.fill" : "clock.arrow.circlepath").font(.caption.weight(.semibold))
            }
            .buttonStyle(.bordered)
            .tint(BiliPalette.rose)
            Menu {
                ForEach([(32, "480P"), (64, "720P"), (80, "1080P"), (112, "1080P+"), (116, "4K")], id: \.0) { item in
                    Button {
                        Task {
                            guard let manager = DownloadManager.shared, model.selectedCID > 0 else { return }
                            if let id = await manager.enqueue(bvid: bvid, cid: model.selectedCID, aid: detail.aid?.value ?? 0,
                                                              title: detail.title ?? "未命名视频", quality: item.0) {
                                actionHint = "已加入离线缓存（\(item.1)）：\(id)"
                            } else {
                                actionHint = "离线下载失败，请检查登录态与网络"
                            }
                        }
                    } label: {
                        Text("缓存 \(item.1)")
                    }
                }
            } label: {
                Label("离线缓存", systemImage: "arrow.down.circle").font(.caption.weight(.semibold))
            }
            .buttonStyle(.bordered)
            .tint(BiliPalette.sky)
            if displayPrefs.showAiSummary {
                Button { showSummary = true } label: {
                    Label("AI 总结", systemImage: "sparkles").font(.caption.weight(.semibold))
                }
                .buttonStyle(.bordered)
                .tint(BiliPalette.violet)
            }
            Button { showListen = true } label: {
                Label("听视频", systemImage: "headphones").font(.caption.weight(.semibold))
            }
            .buttonStyle(.bordered)
            .tint(BiliPalette.rose)
            if let mid = detail.owner?.mid?.value {
                Button { showSpace = true } label: {
                    Label("空间", systemImage: "person.crop.circle").font(.caption.weight(.semibold))
                }
                .buttonStyle(.bordered)
            }
        }
    }

    private func playerPoster(_ detail: VideoDetail) -> some View {
        ZStack {
            PosterImage(url: detail.pic, ratio: 16 / 9, cornerRadius: 16)
            Button {
                guard model.selectedCID > 0 else { return }
                showPlayer = true
            } label: {
                Image(systemName: "play.fill")
                    .font(.system(size: 26))
                    .foregroundStyle(.white)
                    .frame(width: 64, height: 64)
                    .glassSurface(radius: 32)
            }
            .buttonStyle(.plain)
        }
        .padding(.top, 10)
    }

    private func header(_ detail: VideoDetail) -> some View {
        VStack(alignment: .leading, spacing: 10) {
            Text(detail.title ?? "")
                .font(.headline)
                .lineLimit(3)
            HStack(spacing: 14) {
                MetricText(symbol: "play", value: compactCount(detail.stat?.view?.value ?? 0))
                MetricText(symbol: "bubble.left", value: compactCount(detail.stat?.danmaku?.value ?? 0))
                MetricText(symbol: "heart", value: compactCount(detail.stat?.like?.value ?? 0))
                MetricText(symbol: "star", value: compactCount(detail.stat?.favorite?.value ?? 0))
            }
            HStack(spacing: 10) {
                AsyncImage(url: URL(string: detail.owner?.face ?? "")) { phase in
                    if case .success(let img) = phase {
                        img.resizable().scaledToFill()
                    } else {
                        Circle().fill(BiliPalette.brandGradient)
                    }
                }
                .frame(width: 38, height: 38)
                .clipShape(Circle())
                VStack(alignment: .leading, spacing: 2) {
                    Text(detail.owner?.name ?? "UP主").font(.subheadline.weight(.semibold))
                    if let pub = detail.pubdate?.value {
                        Text(Self.formatDate(pub)).font(.caption2).foregroundStyle(.secondary)
                    }
                }
                Spacer()
                if let mid = detail.owner?.mid?.value, mid > 0 {
                    Button {
                        Task { await toggleOwnerFollow(mid) }
                    } label: {
                        Text(ownerFollowing ? "已关注" : "关注")
                            .font(.caption.weight(.semibold))
                    }
                    .buttonStyle(.borderedProminent)
                    .tint(ownerFollowing ? .secondary : BiliPalette.rose)
                    .disabled(ownerFollowLoading)
                    Button {
                        if blockedUps.isBlocked(mid) {
                            blockedUps.remove(mid: mid)
                            actionHint = "已取消拉黑 UP 主"
                        } else {
                            blockedUps.add(mid: mid, name: detail.owner?.name ?? "UP主", face: detail.owner?.face)
                            actionHint = "已加入 UP 主黑名单"
                        }
                    } label: {
                        Image(systemName: blockedUps.isBlocked(mid) ? "person.crop.circle.badge.xmark.fill" : "person.crop.circle.badge.xmark")
                            .font(.caption.weight(.semibold))
                    }
                    .buttonStyle(.bordered)
                    .tint(blockedUps.isBlocked(mid) ? Color.secondary : BiliPalette.rose)
                }
                PillTag(text: "BiliPai 原生播放", tint: BiliPalette.sky)
            }
        }
    }

    private func partSelector(_ pages: [VideoPage]) -> some View {
        VStack(alignment: .leading, spacing: 8) {
            Text("分P · \(pages.count)").font(.subheadline.weight(.semibold))
            ScrollView(.horizontal, showsIndicators: false) {
                HStack(spacing: 8) {
                    ForEach(pages) { page in
                        let active = page.cid?.value == model.selectedCID
                        Button { model.selectPage(page) } label: {
                            Text(page.part ?? "P\(page.page?.value ?? 1)")
                                .font(.caption.weight(.medium))
                                .lineLimit(1)
                                .foregroundStyle(active ? .white : .primary)
                                .padding(.horizontal, 12).padding(.vertical, 7)
                                .background(active ? BiliPalette.rose : Color(.tertiarySystemFill), in: Capsule())
                        }
                        .buttonStyle(.plain)
                    }
                }
            }
        }
    }

    private func description(_ text: String) -> some View {
        VStack(alignment: .leading, spacing: 6) {
            Text(text)
                .font(.footnote)
                .foregroundStyle(.secondary)
                .lineLimit(expandedDesc ? nil : 3)
            Button(expandedDesc ? "收起" : "展开简介") { expandedDesc.toggle() }
                .font(.caption.weight(.semibold))
                .foregroundStyle(BiliPalette.sky)
        }
    }

    private var relatedGrid: some View {
        VStack(alignment: .leading, spacing: 10) {
            Text("接下来播放").font(.subheadline.weight(.bold))
            LazyVGrid(columns: [GridItem(.adaptive(minimum: 155), spacing: 12)], spacing: 16) {
                ForEach(model.related.filter { $0.bvid != bvid }) { item in
                    NavigationLink(value: item.bvid ?? "") { VideoCard(item: item) }
                        .buttonStyle(.plain)
                }
            }
        }
    }

    private static func formatDate(_ ts: Int) -> String {
        let d = Date(timeIntervalSince1970: TimeInterval(ts))
        let f = DateFormatter()
        f.dateFormat = "yyyy-MM-dd"
        return f.string(from: d)
    }
}