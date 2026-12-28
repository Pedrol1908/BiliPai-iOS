import SwiftUI

@MainActor
final class SearchModel: ObservableObject {
    @Published var keyword = ""
    @Published private(set) var results: [FeedItem] = []
    @Published private(set) var users: [SearchUser] = []
    @Published private(set) var bangumi: [SearchMediaBangumi] = []
    @Published private(set) var articles: [SearchArticle] = []
    @Published var category = 0
    @Published private(set) var loading = false
    @Published private(set) var loadingMore = false
    @Published private(set) var hasMore = true
    @Published private(set) var errorMessage: String?
    @Published private(set) var history: [String] = []
    @Published var suggestions: [String] = []
    private let api: BiliAPI
    private let historyKey = "bilipai.search.history"
    private var page = 1

    init(api: BiliAPI) {
        self.api = api
        history = UserDefaults.standard.stringArray(forKey: historyKey) ?? []
    }

    func submit(_ text: String? = nil) async {
        let q = (text ?? keyword).trimmingCharacters(in: .whitespacesAndNewlines)
        guard !q.isEmpty else { return }
        keyword = q
        loading = true
        errorMessage = nil
        page = 1
        hasMore = true
        history = ([q] + history.filter { $0 != q }).prefix(8).map { $0 }
        UserDefaults.standard.set(history, forKey: historyKey)
        do {
            switch category {
            case 1:
                users = try await api.searchUsers(keyword: q)
                hasMore = users.count >= 20
            case 2:
                bangumi = try await api.searchBangumi(keyword: q)
                hasMore = bangumi.count >= 20
            case 3:
                articles = try await api.searchArticles(keyword: q)
                hasMore = articles.count >= 20
            default:
                results = AppearanceSettings.shared.filterStore.apply(to: try await api.search(keyword: q))
                hasMore = results.count >= 20
            }
        } catch {
            errorMessage = error.localizedDescription
        }
        loading = false
    }

    func loadMore() async {
        guard !loading, !loadingMore, hasMore else { return }
        loadingMore = true
        page += 1
        do {
            switch category {
            case 1:
                let more = try await api.searchUsers(keyword: keyword, page: page)
                let existing = Set(users.compactMap { $0.mid?.value })
                let fresh = more.filter { !existing.contains($0.mid?.value ?? -1) }
                users.append(contentsOf: fresh)
                if more.isEmpty || fresh.isEmpty { hasMore = false }
            case 2:
                let more = try await api.searchBangumi(keyword: keyword, page: page)
                let existing = Set(bangumi.compactMap { $0.season_id?.value })
                let fresh = more.filter { !existing.contains($0.season_id?.value ?? -1) }
                bangumi.append(contentsOf: fresh)
                if more.isEmpty || fresh.isEmpty { hasMore = false }
            case 3:
                let more = try await api.searchArticles(keyword: keyword, page: page)
                let existing = Set(articles.compactMap { $0.id?.value })
                let fresh = more.filter { !existing.contains($0.id?.value ?? -1) }
                articles.append(contentsOf: fresh)
                if more.isEmpty || fresh.isEmpty { hasMore = false }
            default:
                let more = try await api.search(keyword: keyword, page: page)
                let existing = Set(results.compactMap { $0.bvid })
                let fresh = more.filter { !existing.contains($0.bvid ?? "") }
                results.append(contentsOf: fresh)
                if more.isEmpty || fresh.isEmpty { hasMore = false }
            }
        } catch {
            errorMessage = error.localizedDescription
        }
        loadingMore = false
    }

    /// 搜索联想词（上游 getSearchSuggest）
    func suggest(_ text: String) async {
        let term = text.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !term.isEmpty else { suggestions = []; return }
        suggestions = (try? await api.searchSuggest(term: term)) ?? []
    }

    func selectCategory(_ index: Int) async {
        category = index
        if !keyword.isEmpty { await submit() }
    }

    func clearHistory() {
        history = []
        UserDefaults.standard.removeObject(forKey: historyKey)
    }
}

struct SearchScreen: View {
    let api: BiliAPI
    let vault: CredentialVault
    @StateObject private var model: SearchModel

    init(api: BiliAPI, vault: CredentialVault) {
        self.api = api
        self.vault = vault
        _model = StateObject(wrappedValue: SearchModel(api: api))
    }

    var body: some View {
        NavigationStack {
            ScrollView {
                LazyVStack(spacing: 16) {
                    categoryBar
                    if model.category == 0 && !model.suggestions.isEmpty && model.results.isEmpty && !model.loading {
                        suggestionList
                    }
                    if model.results.isEmpty && model.users.isEmpty && model.bangumi.isEmpty && model.articles.isEmpty && !model.loading {
                        HotSearchList(api: api) { term in
                            Task { await model.submit(term) }
                        }
                        searchHistory
                    }
                    if let error = model.errorMessage {
                        FeedStateView(message: error) { Task { await model.submit() } }
                    } else if model.category == 1 {
                        ForEach(model.users) { user in
                            NavigationLink {
                                SpaceScreen(mid: user.mid?.value ?? 0, api: api, vault: vault)
                            } label: {
                                HStack(spacing: 10) {
                                    AsyncImage(url: URL(string: user.face ?? "")) { phase in
                                        if case .success(let img) = phase { img.resizable().scaledToFill() }
                                        else { Circle().fill(BiliPalette.brandGradient) }
                                    }
                                    .frame(width: 44, height: 44).clipShape(Circle())
                                    VStack(alignment: .leading) {
                                        Text(user.uname ?? "").font(.subheadline.weight(.semibold))
                                        Text(user.usign ?? "").font(.caption).foregroundStyle(.secondary).lineLimit(1)
                                    }
                                    Spacer()
                                    MetricText(symbol: "person.2", value: compactCount(user.fans?.value ?? 0))
                                }
                                .padding(10).glassSurface(radius: 14)
                            }
                            .buttonStyle(.plain)
                            .task { if user.mid?.value == model.users.last?.mid?.value { await model.loadMore() } }
                        }
                    } else if model.category == 3 {
                        articleList
                    } else if model.category == 2 {
                        LazyVGrid(columns: [GridItem(.adaptive(minimum: 150), spacing: 12)], spacing: 16) {
                            ForEach(model.bangumi) { item in
                                VStack(alignment: .leading, spacing: 6) {
                                    PosterImage(url: item.cover, ratio: 3 / 4, cornerRadius: 12)
                                    Text(item.title ?? "").font(.caption.weight(.semibold)).lineLimit(2)
                                }
                                .task { if item.season_id?.value == model.bangumi.last?.season_id?.value { await model.loadMore() } }
                            }
                        }
                    } else {
                        LazyVGrid(columns: [GridItem(.adaptive(minimum: 155), spacing: 12)], spacing: 16) {
                            ForEach(model.results) { item in
                                NavigationLink(value: item.bvid ?? "") { VideoCard(item: item) }
                                    .buttonStyle(.plain)
                                    .task { if item.bvid == model.results.last?.bvid { await model.loadMore() } }
                            }
                        }
                    }
                    if model.loadingMore { ProgressView().tint(BiliPalette.rose) }
                }
                .padding(14)
            }
            .navigationTitle("搜索")
            .searchable(text: $model.keyword, prompt: "视频、UP主、番剧")
            .onSubmit(of: .search) { Task { await model.submit() } }
            .onChange(of: model.keyword) { _, newValue in
                Task { await model.suggest(newValue) }
            }
            .overlay {
                if model.loading { ProgressView().tint(BiliPalette.rose) }
            }
            .navigationDestination(for: String.self) { bvid in
                VideoDetailView(bvid: bvid, api: api, vault: vault)
            }
        }
    }

    private var suggestionList: some View {
        VStack(alignment: .leading, spacing: 2) {
            ForEach(Array(model.suggestions.prefix(8).enumerated()), id: \.offset) { _, term in
                Button {
                    Task {
                        model.suggestions = []
                        await model.submit(term)
                    }
                } label: {
                    HStack(spacing: 8) {
                        Image(systemName: "magnifyingglass").font(.caption).foregroundStyle(.secondary)
                        Text(term).font(.subheadline).foregroundStyle(.primary)
                        Spacer()
                    }
                    .padding(.vertical, 8)
                    .padding(.horizontal, 10)
                    .contentShape(Rectangle())
                }
                .buttonStyle(.plain)
            }
        }
        .glassSurface(radius: 14)
    }

    private var categoryBar: some View {
        HStack(spacing: 8) {
            ForEach([(0, "视频"), (1, "UP主"), (2, "番剧"), (3, "专栏")], id: \.0) { tab in
                Button { Task { await model.selectCategory(tab.0) } } label: {
                    Text(tab.1).font(.caption.weight(.semibold))
                        .foregroundStyle(model.category == tab.0 ? .white : .secondary)
                        .padding(.horizontal, 14).padding(.vertical, 6)
                        .background {
                            if model.category == tab.0 { Capsule().fill(BiliPalette.rose) }
                            else { Capsule().fill(.ultraThinMaterial) }
                        }
                }
                .buttonStyle(.plain)
            }
            Spacer()
        }
    }

    private var articleList: some View {
        VStack(spacing: 10) {
            ForEach(model.articles.indices, id: \.self) { idx in
                let article = model.articles[idx]
                NavigationLink {
                    ArticleScreen(articleID: article.id?.value ?? 0, api: api)
                } label: {
                    VStack(alignment: .leading, spacing: 6) {
                        Text(article.title ?? "").font(.subheadline.weight(.semibold)).lineLimit(2)
                        Text(article.desc ?? "").font(.caption).foregroundStyle(.secondary).lineLimit(2)
                        HStack(spacing: 10) {
                            Text(article.author ?? "").font(.caption2).foregroundStyle(.secondary)
                            Spacer()
                            MetricText(symbol: "eye", value: compactCount(article.view?.value ?? 0))
                        }
                    }
                    .padding(12)
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .glassSurface(radius: 14)
                }
                .buttonStyle(.plain)
                .task { if idx == model.articles.count - 1 { await model.loadMore() } }
            }
        }
    }

    private var searchHistory: some View {
        VStack(alignment: .leading, spacing: 10) {
            HStack {
                Text("搜索历史").font(.subheadline.weight(.semibold))
                Spacer()
                Button("清空") { model.clearHistory() }.font(.caption).foregroundStyle(.secondary)
            }
            if model.history.isEmpty {
                Text("输入关键词，使用 wbi 签名搜索 B 站视频")
                    .font(.footnote).foregroundStyle(.secondary)
            } else {
                FlowChips(items: model.history) { term in
                    Task { await model.submit(term) }
                }
            }
        }
        .padding(.top, 20)
    }
}

struct FlowChips: View {
    let items: [String]
    let onTap: (String) -> Void
    var body: some View {
        LazyVGrid(columns: [GridItem(.adaptive(minimum: 85), spacing: 8)], spacing: 8) {
            ForEach(items, id: \.self) { item in
                Button { onTap(item) } label: {
                    Text(item).font(.caption).lineLimit(1)
                        .padding(.horizontal, 10).padding(.vertical, 7)
                        .background(.ultraThinMaterial, in: Capsule())
                }
                .buttonStyle(.plain)
            }
        }
    }
}