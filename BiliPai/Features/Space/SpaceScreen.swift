import SwiftUI

@MainActor
final class SpaceModel: ObservableObject {
    @Published private(set) var card: SpaceCard?
    @Published private(set) var videos: [FeedItem] = []
    @Published private(set) var dynamics: [DynamicEntry] = []
    @Published private(set) var opusItems: [SpaceOpusItem] = []
    @Published private(set) var opusCollections: [SpaceOpusCollection] = []
    @Published private(set) var opusLoading = false
    @Published private(set) var opusError: String?
    @Published private(set) var opusFilter = "all"
    @Published private(set) var audios: [SpaceAudioItem] = []
    @Published private(set) var audioLoading = false
    @Published private(set) var audioError: String?
    @Published private(set) var articles: [SpaceArticleItem] = []
    @Published private(set) var articleLoading = false
    @Published private(set) var articleError: String?
    private var articlePage = 1
    private var articleHasMore = true
    @Published private(set) var cheese: [SpaceCheeseItem] = []
    @Published private(set) var cheeseLoading = false
    @Published private(set) var cheeseError: String?
    private var cheesePage = 1
    private var cheeseHasMore = true
    private var opusNext = ""
    private var opusHasMore = true
    @Published private(set) var loading = false
    @Published private(set) var errorMessage: String?
    @Published private(set) var videoLoading = false
    @Published private(set) var videoError: String?
    @Published var videoOrder = "pubdate"
    @Published var videoKeyword = ""
    private var videoPage = 1
    private var videoHasMore = true
    private let api: BiliAPI
    let mid: Int
    init(api: BiliAPI, mid: Int) { self.api = api; self.mid = mid }

    func load() async {
        loading = true
        errorMessage = nil
        do {
            card = try await api.spaceCard(mid: mid).card
        } catch { errorMessage = error.localizedDescription }
        dynamics = (try? await api.dynamics(hostUID: mid)) ?? []
        await loadVideos(reset: true)
        loading = false
    }

    /// 投稿列表（支持排序与关键词搜索，分页追加）
    func loadVideos(reset: Bool = false) async {
        guard !videoLoading else { return }
        if reset { videoPage = 1; videoHasMore = true }
        else if !videoHasMore { return }
        videoLoading = true
        videoError = nil
        do {
            let pageItems = try await api.spaceVideos(mid: mid, page: videoPage, order: videoOrder, keyword: videoKeyword)
            if reset {
                videos = pageItems
            } else {
                let existing = Set(videos.compactMap { $0.bvid })
                videos.append(contentsOf: pageItems.filter { !existing.contains($0.bvid ?? "") })
            }
            videoHasMore = pageItems.count >= 20
            videoPage += 1
        } catch {
            videoError = error.localizedDescription
        }
        videoLoading = false
    }

    func selectVideoOrder(_ order: String) async {
        guard order != videoOrder else { return }
        videoOrder = order
        await loadVideos(reset: true)
    }

    func loadOpus(reset: Bool = false) async {
        if opusLoading { return }
        if !reset && !opusHasMore { return }
        opusLoading = true
        opusError = nil
        do {
            let page = try await api.spaceOpus(mid: mid, next: reset ? "" : opusNext, filter: opusFilter)
            if reset {
                opusItems = page.items
                opusCollections = page.collections
            } else {
                let existing = Set(opusItems.map { $0.id })
                opusItems.append(contentsOf: page.items.filter { !existing.contains($0.id) })
                if opusCollections.isEmpty { opusCollections = page.collections }
            }
            opusNext = page.next
            opusHasMore = !page.next.isEmpty
        } catch {
            opusError = error.localizedDescription
        }
        opusLoading = false
    }

    func selectOpusFilter(_ meta: String) async {
        guard meta != opusFilter else { return }
        opusFilter = meta
        opusItems = []
        opusCollections = []
        opusNext = ""
        opusHasMore = true
        await loadOpus(reset: true)
    }

    /// UP主音频列表（上游 getSpaceAudioList）
    func loadAudio() async {
        guard !audioLoading else { return }
        audioLoading = true
        audioError = nil
        do {
            audios = try await api.spaceAudioList(uid: mid)
        } catch {
            audioError = error.localizedDescription
        }
        audioLoading = false
    }

    /// UP主空间专栏列表（上游 getSpaceArticleList / x/space/wbi/article）
    func loadArticles(reset: Bool = false) async {
        guard !articleLoading else { return }
        if reset { articlePage = 1; articleHasMore = true }
        else if !articleHasMore { return }
        articleLoading = true
        articleError = nil
        do {
            let page = try await api.spaceArticles(mid: mid, page: articlePage)
            if reset {
                articles = page.items
            } else {
                let existing = Set(articles.map { $0.id })
                articles.append(contentsOf: page.items.filter { !existing.contains($0.id) })
            }
            articleHasMore = page.hasMore && !page.items.isEmpty
            articlePage += 1
        } catch {
            articleError = error.localizedDescription
        }
        articleLoading = false
    }

    /// UP主空间课堂（上游 getSpaceCheese / pugv/app/web/season/page）
    func loadCheese(reset: Bool = false) async {
        guard !cheeseLoading else { return }
        if reset { cheesePage = 1; cheeseHasMore = true }
        else if !cheeseHasMore { return }
        cheeseLoading = true
        cheeseError = nil
        do {
            let page = try await api.spaceCheese(mid: mid, page: cheesePage)
            if reset {
                cheese = page.items
            } else {
                let existing = Set(cheese.map { $0.id })
                cheese.append(contentsOf: page.items.filter { !existing.contains($0.id) })
            }
            cheeseHasMore = page.hasNext && !page.items.isEmpty
            cheesePage += 1
        } catch {
            cheeseError = error.localizedDescription
        }
        cheeseLoading = false
    }
}

struct SpaceTabItem: Identifiable {
    let id: Int
    let title: String
}

struct SpaceScreen: View {
    let mid: Int
    let api: BiliAPI
    let vault: CredentialVault
    @StateObject private var model: SpaceModel
    @State private var mode = 0
    @State private var showUpowerRank = false
    @State private var showGuard = false
    @State private var followingSpace = false
    @State private var followLoadingSpace = false
    @State private var dynamicQuery = ""

    private var filteredDynamics: [DynamicEntry] {
        let q = dynamicQuery.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !q.isEmpty else { return model.dynamics }
        return model.dynamics.filter { entry in
            let parsed = DynamicModel.parseCard(entry.card)
            return parsed.text.localizedCaseInsensitiveContains(q) || (entry.displayUser?.uname ?? "").localizedCaseInsensitiveContains(q)
        }
    }

    private var tabs: [SpaceTabItem] {
        [
            SpaceTabItem(id: 0, title: "投稿 \(model.videos.count)"),
            SpaceTabItem(id: 1, title: "动态 \(model.dynamics.count)"),
            SpaceTabItem(id: 2, title: "图文 \(model.opusItems.count)"),
            SpaceTabItem(id: 3, title: "合集"),
            SpaceTabItem(id: 4, title: "音频 \(model.audios.count)"),
            SpaceTabItem(id: 5, title: "专栏 \(model.articles.count)"),
            SpaceTabItem(id: 6, title: "课堂 \(model.cheese.count)")
        ]
    }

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
                ScrollView(.horizontal, showsIndicators: false) {
                    HStack(spacing: 8) {
                        ForEach(tabs) { tab in
                            Button { mode = tab.id } label: {
                                Text(tab.title).font(.caption.weight(.semibold))
                                    .foregroundStyle(mode == tab.id ? .white : .primary)
                                    .padding(.horizontal, 12).padding(.vertical, 6)
                                    .background {
                                        if mode == tab.id { Capsule().fill(BiliPalette.rose) }
                                        else { Capsule().fill(.ultraThinMaterial) }
                                    }
                            }
                            .buttonStyle(.plain)
                        }
                    }
                }
                if let error = model.errorMessage, model.videos.isEmpty {
                    FeedStateView(message: error) { Task { await model.load() } }
                } else if mode == 0 {
                    videoSection
                } else if mode == 1 {
                    dynamicList
                } else if mode == 2 {
                    opusSection
                } else if mode == 3 {
                    SpaceCollectionsView(mid: mid, api: api, vault: vault)
                } else if mode == 4 {
                    audioList
                } else if mode == 5 {
                    articleSection
                } else {
                    cheeseSection
                }
            }
            .padding(14)
        }
        .navigationTitle("个人空间")
        .navigationBarTitleDisplayMode(.inline)
        .refreshable { await model.load() }
        .task {
            await model.load()
            if mid != vault.profile?.mid, vault.isLoggedIn {
                followingSpace = (try? await api.relationFollowing(mid: mid)) ?? false
            }
        }
        .task(id: mode) {
            if mode == 2 && model.opusItems.isEmpty && !model.opusLoading {
                await model.loadOpus(reset: true)
            }
            if mode == 4 && model.audios.isEmpty && !model.audioLoading {
                await model.loadAudio()
            }
            if mode == 5 && model.articles.isEmpty && !model.articleLoading {
                await model.loadArticles(reset: true)
            }
            if mode == 6 && model.cheese.isEmpty && !model.cheeseLoading {
                await model.loadCheese(reset: true)
            }
        }
        .navigationDestination(for: String.self) { bvid in
            VideoDetailView(bvid: bvid, api: api, vault: vault)
        }
        .sheet(isPresented: $showUpowerRank) {
            SpaceUpowerRankSheet(upMid: mid, upName: model.card?.name ?? "UP主", api: api)
        }
        .sheet(isPresented: $showGuard) {
            SpaceGuardSheet(ruid: mid, upName: model.card?.name ?? "UP主", api: api)
        }
    }

    @ViewBuilder
    private var cheeseSection: some View {
        if model.cheeseLoading && model.cheese.isEmpty {
            ProgressView().tint(BiliPalette.rose).padding(.top, 40).frame(maxWidth: .infinity)
        } else if let error = model.cheeseError, model.cheese.isEmpty {
            FeedStateView(message: error) { Task { await model.loadCheese(reset: true) } }
        } else if model.cheese.isEmpty {
            Text("暂无课堂课程").font(.footnote).foregroundStyle(.secondary).padding(.top, 20).frame(maxWidth: .infinity)
        } else {
            LazyVGrid(columns: [GridItem(.adaptive(minimum: 155), spacing: 12)], spacing: 14) {
                ForEach(model.cheese) { item in
                    NavigationLink {
                        if let url = URL(string: item.displayURL) {
                            WebScreen(url: url, title: item.displayTitle)
                        }
                    } label: {
                        cheeseCard(item)
                    }
                    .buttonStyle(.plain)
                    .onAppear {
                        if item.id == model.cheese.last?.id {
                            Task { await model.loadCheese() }
                        }
                    }
                }
            }
            if model.cheeseLoading {
                ProgressView().tint(BiliPalette.rose).padding(.vertical, 8).frame(maxWidth: .infinity)
            } else if let error = model.cheeseError {
                Text(error).font(.caption2).foregroundStyle(.secondary)
            }
        }
    }

    private func cheeseCard(_ item: SpaceCheeseItem) -> some View {
        VStack(alignment: .leading, spacing: 6) {
            PosterImage(url: item.cover, ratio: 16.0 / 9.0, cornerRadius: 12)
            Text(item.displayTitle).font(.subheadline.weight(.semibold)).lineLimit(2)
            if let marks = item.marks, !marks.isEmpty {
                Text(marks.prefix(2).joined(separator: " · "))
                    .font(.caption2).foregroundStyle(BiliPalette.sky).lineLimit(1)
            }
            if let ctime = item.ctime, !ctime.isEmpty {
                Text(ctime).font(.caption2).foregroundStyle(.secondary).lineLimit(1)
            }
        }
        .padding(10)
        .frame(maxWidth: .infinity, alignment: .leading)
        .glassSurface(radius: 14)
    }

    @ViewBuilder
    private var articleSection: some View {
        if model.articleLoading && model.articles.isEmpty {
            ProgressView().tint(BiliPalette.rose).padding(.top, 40).frame(maxWidth: .infinity)
        } else if let error = model.articleError, model.articles.isEmpty {
            FeedStateView(message: error) { Task { await model.loadArticles(reset: true) } }
        } else if model.articles.isEmpty {
            Text("暂无专栏文章").font(.footnote).foregroundStyle(.secondary).padding(.top, 20).frame(maxWidth: .infinity)
        } else {
            VStack(spacing: 10) {
                ForEach(model.articles) { item in
                    articleRow(item)
                        .onAppear {
                            if item.id == model.articles.last?.id {
                                Task { await model.loadArticles() }
                            }
                        }
                }
                if model.articleLoading {
                    ProgressView().tint(BiliPalette.rose).padding(.vertical, 8)
                } else if let error = model.articleError {
                    Text(error).font(.caption2).foregroundStyle(.secondary)
                }
            }
        }
    }

    @ViewBuilder
    private func articleRow(_ item: SpaceArticleItem) -> some View {
        if let url = URL(string: item.displayJumpUrl), !item.displayJumpUrl.isEmpty {
            Link(destination: url) { articleCard(item) }.buttonStyle(.plain)
        } else {
            articleCard(item)
        }
    }

    private func articleCard(_ item: SpaceArticleItem) -> some View {
        VStack(alignment: .leading, spacing: 8) {
            if let cover = item.displayImageUrls.first, !cover.isEmpty {
                PosterImage(url: cover, ratio: 16.0 / 9.0, cornerRadius: 12)
                    .frame(maxWidth: .infinity)
            }
            Text(item.displayTitle).font(.subheadline.weight(.semibold)).lineLimit(2)
            if !item.displaySummary.isEmpty {
                Text(item.displaySummary).font(.caption2).foregroundStyle(.secondary).lineLimit(2)
            }
            HStack(spacing: 10) {
                if let view = item.stats?.view?.value {
                    MetricText(symbol: "eye", value: compactCount(view))
                }
                if let like = item.stats?.like?.value, like > 0 {
                    MetricText(symbol: "hand.thumbsup", value: compactCount(like))
                }
                if let ts = item.publishTime?.value, ts > 0 {
                    Text(Self.relativeTime(ts)).font(.caption2).foregroundStyle(.secondary)
                }
                Spacer(minLength: 0)
            }
        }
        .padding(12)
        .frame(maxWidth: .infinity, alignment: .leading)
        .glassSurface(radius: 14)
    }

    @ViewBuilder
    private var audioList: some View {
        if model.audioLoading && model.audios.isEmpty {
            ProgressView().tint(BiliPalette.rose).padding(.top, 40).frame(maxWidth: .infinity)
        } else if let error = model.audioError, model.audios.isEmpty {
            FeedStateView(message: error) { Task { await model.loadAudio() } }
        } else if model.audios.isEmpty {
            Text("暂无音频投稿").font(.footnote).foregroundStyle(.secondary).padding(.top, 20).frame(maxWidth: .infinity)
        } else {
            VStack(spacing: 10) {
                ForEach(model.audios) { item in
                    audioRow(item)
                }
            }
        }
    }

    @ViewBuilder
    private func audioRow(_ item: SpaceAudioItem) -> some View {
        if let bvid = item.bvid, !bvid.isEmpty {
            NavigationLink(value: bvid) { audioCard(item) }.buttonStyle(.plain)
        } else {
            audioCard(item)
        }
    }

    private func audioCard(_ item: SpaceAudioItem) -> some View {
        HStack(spacing: 10) {
            PosterImage(url: item.cover, ratio: 1, cornerRadius: 10).frame(width: 56, height: 56)
            VStack(alignment: .leading, spacing: 4) {
                Text(item.title ?? "音频").font(.subheadline.weight(.semibold)).lineLimit(2)
                Text(item.author ?? item.uname ?? "UP主").font(.caption2).foregroundStyle(.secondary).lineLimit(1)
                HStack(spacing: 8) {
                    MetricText(symbol: "play", value: compactCount(item.displayPlayCount))
                    if let d = item.duration?.value {
                        Text(Self.durationText(d)).font(.caption2).foregroundStyle(.secondary)
                    }
                }
            }
            Spacer(minLength: 0)
        }
        .padding(10)
        .frame(maxWidth: .infinity, alignment: .leading)
        .glassSurface(radius: 14)
    }

    private static func durationText(_ seconds: Int) -> String {
        let total = max(0, seconds)
        if total >= 3600 { return String(format: "%d:%02d:%02d", total / 3600, (total % 3600) / 60, total % 60) }
        return String(format: "%d:%02d", total / 60, total % 60)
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

    private func toggleSpaceFollow() async {
        guard vault.isLoggedIn else { return }
        guard !followLoadingSpace else { return }
        followLoadingSpace = true
        do {
            _ = try await api.modifyRelation(fid: mid, follow: !followingSpace)
            followingSpace.toggle()
        } catch { }
        followLoadingSpace = false
    }

    private var followRow: some View {
        ScrollView(.horizontal, showsIndicators: false) {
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
                if mid != vault.profile?.mid {
                    Button { Task { await toggleSpaceFollow() } } label: {
                        Label(followingSpace ? "已关注" : "关注", systemImage: followingSpace ? "checkmark.circle.fill" : "person.badge.plus")
                            .font(.caption.weight(.semibold))
                            .foregroundStyle(followingSpace ? Color.primary : Color.white)
                            .padding(.horizontal, 14).padding(.vertical, 8)
                            .background {
                                if followingSpace { Capsule().fill(.ultraThinMaterial) }
                                else { Capsule().fill(BiliPalette.rose) }
                            }
                    }
                    .buttonStyle(.plain)
                    .disabled(followLoadingSpace)
                }
                Button { showUpowerRank = true } label: {
                    Text("充电排行").font(.caption.weight(.semibold))
                        .padding(.horizontal, 14).padding(.vertical, 8).glassSurface(radius: 12)
                }
                .buttonStyle(.plain)
                Button { showGuard = true } label: {
                    Text("舰队").font(.caption.weight(.semibold))
                        .padding(.horizontal, 14).padding(.vertical, 8).glassSurface(radius: 12)
                }
                .buttonStyle(.plain)
            }
        }
    }

    private var videoOrderName: String {
        switch model.videoOrder {
        case "click": return "最多播放"
        case "stow": return "最多收藏"
        default: return "最新发布"
        }
    }

    @ViewBuilder
    private var videoSection: some View {
        VStack(alignment: .leading, spacing: 10) {
            HStack(spacing: 8) {
                Menu {
                    Button { Task { await model.selectVideoOrder("pubdate") } } label: { Label("最新发布", systemImage: model.videoOrder == "pubdate" ? "checkmark" : "clock") }
                    Button { Task { await model.selectVideoOrder("click") } } label: { Label("最多播放", systemImage: model.videoOrder == "click" ? "checkmark" : "play.circle") }
                    Button { Task { await model.selectVideoOrder("stow") } } label: { Label("最多收藏", systemImage: model.videoOrder == "stow" ? "checkmark" : "star") }
                } label: {
                    Label(videoOrderName, systemImage: "arrow.up.arrow.down").font(.caption.weight(.semibold))
                }
                TextField("搜索该 UP 主投稿", text: $model.videoKeyword)
                    .textFieldStyle(.roundedBorder)
                    .onSubmit { Task { await model.loadVideos(reset: true) } }
                Button { Task { await model.loadVideos(reset: true) } } label: {
                    Image(systemName: "magnifyingglass").foregroundStyle(BiliPalette.rose)
                }
                .buttonStyle(.plain)
            }
            if let error = model.videoError, model.videos.isEmpty {
                FeedStateView(message: error) { Task { await model.loadVideos(reset: true) } }
            } else if model.videos.isEmpty && !model.videoLoading {
                Text("暂无投稿").font(.footnote).foregroundStyle(.secondary).padding(.top, 20).frame(maxWidth: .infinity)
            } else {
                LazyVGrid(columns: [GridItem(.adaptive(minimum: 155), spacing: 12)], spacing: 16) {
                    ForEach(model.videos) { item in
                        NavigationLink(value: item.bvid ?? "") { VideoCard(item: item) }
                            .buttonStyle(.plain)
                            .onAppear {
                                if item.bvid == model.videos.last?.bvid {
                                    Task { await model.loadVideos() }
                                }
                            }
                    }
                }
                if model.videoLoading {
                    ProgressView().tint(BiliPalette.rose).padding(.vertical, 8)
                } else if let error = model.videoError {
                    Text(error).font(.caption2).foregroundStyle(.secondary)
                }
            }
        }
    }

    private var dynamicList: some View {
        VStack(alignment: .leading, spacing: 12) {
            if model.dynamics.isEmpty {
                Text("暂无公开动态").font(.footnote).foregroundStyle(.secondary).padding(.top, 20)
            } else {
                HStack(spacing: 8) {
                    Image(systemName: "magnifyingglass").font(.caption).foregroundStyle(.secondary)
                    TextField("搜索空间动态", text: $dynamicQuery).font(.caption)
                    if !dynamicQuery.isEmpty {
                        Button { dynamicQuery = "" } label: { Image(systemName: "xmark.circle.fill").font(.caption).foregroundStyle(.secondary) }.buttonStyle(.plain)
                    }
                }
                .padding(.horizontal, 10).padding(.vertical, 6)
                .background(.ultraThinMaterial, in: Capsule())
                if filteredDynamics.isEmpty {
                    Text("没有匹配的动态").font(.footnote).foregroundStyle(.secondary).padding(.top, 20)
                }
                ForEach(filteredDynamics) { entry in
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

    private var opusSection: some View {
        VStack(alignment: .leading, spacing: 12) {
            opusFilterRow
            if !model.opusCollections.isEmpty { opusCollectionsRow }
            if let error = model.opusError, model.opusItems.isEmpty {
                FeedStateView(message: error) { Task { await model.loadOpus(reset: true) } }
            } else if model.opusItems.isEmpty && model.opusLoading {
                ProgressView().tint(BiliPalette.rose).padding(.top, 40).frame(maxWidth: .infinity)
            } else if model.opusItems.isEmpty {
                Text("暂无图文内容").font(.footnote).foregroundStyle(.secondary).padding(.top, 20).frame(maxWidth: .infinity)
            } else {
                LazyVGrid(columns: [GridItem(.adaptive(minimum: 155), spacing: 12)], spacing: 14) {
                    ForEach(model.opusItems) { item in
                        NavigationLink {
                            opusDestination(item)
                        } label: {
                            opusCard(item)
                        }
                        .buttonStyle(.plain)
                        .onAppear {
                            if item.id == model.opusItems.last?.id {
                                Task { await model.loadOpus() }
                            }
                        }
                    }
                }
                if model.opusLoading {
                    ProgressView().tint(BiliPalette.rose).padding(.vertical, 8).frame(maxWidth: .infinity)
                } else if let error = model.opusError {
                    Text(error).font(.caption2).foregroundStyle(.secondary)
                }
            }
        }
    }

    private var opusFilterRow: some View {
        HStack(spacing: 8) {
            ForEach([("all", "全部"), ("article", "图文"), ("video", "视频")], id: \.0) { item in
                Button {
                    Task { await model.selectOpusFilter(item.0) }
                } label: {
                    Text(item.1).font(.caption.weight(.semibold))
                        .foregroundStyle(model.opusFilter == item.0 ? .white : .primary)
                        .padding(.horizontal, 12).padding(.vertical, 6)
                        .background {
                            if model.opusFilter == item.0 { Capsule().fill(BiliPalette.rose) }
                            else { Capsule().fill(.ultraThinMaterial) }
                        }
                }
                .buttonStyle(.plain)
            }
            Spacer()
        }
    }

    private var opusCollectionsRow: some View {
        VStack(alignment: .leading, spacing: 6) {
            Text("合集").font(.caption.weight(.semibold)).foregroundStyle(.secondary)
            ScrollView(.horizontal, showsIndicators: false) {
                HStack(spacing: 10) {
                    ForEach(model.opusCollections) { col in
                        VStack(alignment: .leading, spacing: 4) {
                            if let url = URL(string: col.cover) {
                                AsyncImage(url: url) { phase in
                                    if case .success(let img) = phase { img.resizable().scaledToFill() }
                                    else { Rectangle().fill(.ultraThinMaterial) }
                                }
                                .frame(width: 124, height: 70)
                                .clipShape(RoundedRectangle(cornerRadius: 8))
                            }
                            Text(col.title.isEmpty ? "合集" : col.title).font(.caption.weight(.semibold)).lineLimit(1)
                            if !col.subtitle.isEmpty {
                                Text(col.subtitle).font(.caption2).foregroundStyle(.secondary).lineLimit(1)
                            }
                        }
                        .frame(width: 124, alignment: .leading)
                        .padding(8)
                        .glassSurface(radius: 12)
                    }
                }
            }
        }
    }

    private func opusCard(_ item: SpaceOpusItem) -> some View {
        VStack(alignment: .leading, spacing: 6) {
            if let coverURL = item.cover?.url, let url = URL(string: coverURL) {
                AsyncImage(url: url) { phase in
                    if case .success(let img) = phase { img.resizable().scaledToFill() }
                    else { Rectangle().fill(.ultraThinMaterial) }
                }
                .frame(height: 110)
                .frame(maxWidth: .infinity)
                .clipped()
                .clipShape(RoundedRectangle(cornerRadius: 10))
            }
            Text(item.title.isEmpty ? "图文" : item.title).font(.footnote.weight(.semibold)).lineLimit(2)
            if !item.displayStats.isEmpty {
                Text(item.displayStats.joined(separator: " · ")).font(.caption2).foregroundStyle(.secondary).lineLimit(1)
            }
        }
        .padding(8)
        .frame(maxWidth: .infinity, alignment: .leading)
        .glassSurface(radius: 14)
    }

    @ViewBuilder
    private func opusDestination(_ item: SpaceOpusItem) -> some View {
        if let url = URL(string: item.jumpURL) {
            WebScreen(url: url, title: "图文")
        } else {
            EmptyView()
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