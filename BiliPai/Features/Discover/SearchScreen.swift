import SwiftUI

@MainActor
final class SearchModel: ObservableObject {
    @Published var keyword = ""
    @Published private(set) var results: [FeedItem] = []
    @Published private(set) var users: [SearchUser] = []
    @Published private(set) var bangumi: [SearchMediaBangumi] = []
    @Published private(set) var articles: [SearchArticle] = []
    @Published private(set) var liveRooms: [LiveSearchRoom] = []
    @Published var liveOrder = "online"
    @Published var category = 0
    @Published private(set) var loading = false
    @Published private(set) var loadingMore = false
    @Published private(set) var hasMore = true
    @Published private(set) var errorMessage: String?
    @Published private(set) var history: [String] = []
    @Published var suggestions: [String] = []
    @Published var order = "totalrank"
    @Published var duration = 0
    @Published var pubRange = 0
    @Published var upOrder = "0"
    @Published var orderSort = 0
    @Published var userType = 0
    @Published var articleCategory = 0
    private let api: BiliAPI
    private let historyKey = "bilipai.search.history"
    private var page = 1
    private var sessionId: Int64 = SEARCH_SESSION_ID_INITIAL

    init(api: BiliAPI, initialKeyword: String = "") {
        self.api = api
        keyword = initialKeyword
        history = UserDefaults.standard.stringArray(forKey: historyKey) ?? []
    }

    func submit(_ text: String? = nil) async {
        let q = resolveSearchSubmittedQuerySpec(query: text ?? keyword)
        guard !q.isEmpty else { return }
        keyword = q
        loading = true
        errorMessage = nil
        page = 1
        hasMore = true
        sessionId = resolveSearchSessionIdNextSpec(current: sessionId)
        let requestSession = sessionId
        if shouldRecordSearchHistorySpec(privacyMode: IncognitoSettings.shared.enabled, recordEnabled: true) {
            history = resolveSearchHistoryImport(candidates: [q], existing: history, maxEntries: 8)
            UserDefaults.standard.set(history, forKey: historyKey)
        }
        do {
            switch category {
            case 1:
                users = try await api.searchUsers(keyword: q, order: upOrder, orderSort: orderSort, userType: userType)
                hasMore = users.count >= 20
            case 2:
                bangumi = try await api.searchBangumi(keyword: q)
                hasMore = bangumi.count >= 20
            case 3:
                articles = try await api.searchArticles(keyword: q, order: order, categoryId: articleCategory)
                hasMore = articles.count >= 20
            case 4:
                let live = try await api.searchLiveRooms(keyword: q, order: liveOrder)
                liveRooms = live.rooms
                hasMore = live.hasMore
            default:
                let raw = try await api.search(keyword: q, order: order, duration: duration, pubBegin: pubBegin, pubEnd: pubEnd)
                if shouldApplySearchResponseSpec(responseSessionId: requestSession, currentSessionId: sessionId) {
                    results = FilterHistoryStore.shared.applyVideoFilters(raw)
                    hasMore = results.count >= 20
                }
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
                let more = try await api.searchUsers(keyword: keyword, page: page, order: upOrder, orderSort: orderSort, userType: userType)
                let existing = Set(users.compactMap { $0.mid?.value })
                let fresh = more.filter { !existing.contains($0.mid?.value ?? -1) }
                users.append(contentsOf: fresh)
                if more.isEmpty || fresh.isEmpty { hasMore = false }
            case 2:
                let more = try await api.searchBangumi(keyword: keyword, page: page)
                let existing = Set(bangumi.compactMap { $0.seasonId?.value })
                let fresh = more.filter { !existing.contains($0.seasonId?.value ?? -1) }
                bangumi.append(contentsOf: fresh)
                if more.isEmpty || fresh.isEmpty { hasMore = false }
            case 3:
                let more = try await api.searchArticles(keyword: keyword, page: page, order: order, categoryId: articleCategory)
                let existing = Set(articles.compactMap { $0.id?.value })
                let fresh = more.filter { !existing.contains($0.id?.value ?? -1) }
                articles.append(contentsOf: fresh)
                if more.isEmpty || fresh.isEmpty { hasMore = false }
            case 4:
                let live = try await api.searchLiveRooms(keyword: keyword, page: page, order: liveOrder)
                let existing = Set(liveRooms.compactMap { $0.roomid?.value })
                let fresh = live.rooms.filter { !existing.contains($0.roomid?.value ?? -1) }
                liveRooms.append(contentsOf: fresh)
                if live.rooms.isEmpty || fresh.isEmpty { hasMore = false } else { hasMore = live.hasMore }
            default:
                let more = try await api.search(keyword: keyword, page: page, order: order, duration: duration, pubBegin: pubBegin, pubEnd: pubEnd)
                let filtered = FilterHistoryStore.shared.applyVideoFilters(more)
                let existing = Set(results.compactMap { $0.bvid })
                let fresh = filtered.filter { !existing.contains($0.bvid ?? "") }
                results.append(contentsOf: fresh)
                if more.isEmpty || fresh.isEmpty { hasMore = false }
            }
        } catch {
            errorMessage = error.localizedDescription
        }
        loadingMore = false
    }

    /// 视频结果滚动到末尾时自动加载下一页（拆出辅助方法，降低 SwiftUI body 类型检查复杂度）
    func loadMoreIfNeeded(_ item: FeedItem) async {
        guard item.bvid == results.last?.bvid else { return }
        await loadMore()
    }

    func loadMoreIfNeeded(user: SearchUser) async {
        guard user.mid?.value == users.last?.mid?.value else { return }
        await loadMore()
    }

    func loadMoreIfNeeded(bangumi item: SearchMediaBangumi) async {
        guard item.seasonId?.value == bangumi.last?.seasonId?.value else { return }
        await loadMore()
    }

    var hasAnyResults: Bool {
        !results.isEmpty || !users.isEmpty || !bangumi.isEmpty || !articles.isEmpty || !liveRooms.isEmpty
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

    private var pubBegin: Int? {
        guard pubRange > 0 else { return nil }
        let seconds: Int
        switch pubRange {
        case 1: seconds = 86400
        case 2: seconds = 7 * 86400
        case 3: seconds = 30 * 86400
        default: seconds = 365 * 86400
        }
        return Int(Date().timeIntervalSince1970) - seconds
    }

    private var pubEnd: Int? {
        pubRange > 0 ? Int(Date().timeIntervalSince1970) : nil
    }

    /// 筛选条件变更后重新搜索（保留关键词）
    func reloadForFilter() async {
        guard !keyword.isEmpty else { return }
        await submit()
    }

    /// 搜索历史导入导出能力（剪贴板是否有文本 + 可导出/可导入判定由 `SearchHistoryTransferPolicy` 给出）
    var historyTransferSpec: SearchHistoryTransferSpec {
        resolveSearchHistoryTransferSpec(history: history, clipboardHasText: UIPasteboard.general.hasStrings, maxEntries: 8)
    }

    /// 导出当前搜索历史为按行文本（用于复制到剪贴板）
    func exportHistoryText() -> String {
        resolveSearchHistoryExportText(history: history)
    }

    func clearHistory() {
        history = []
        UserDefaults.standard.removeObject(forKey: historyKey)
    }

    func removeHistory(_ term: String) {
        history.removeAll { $0 == term }
        UserDefaults.standard.set(history, forKey: historyKey)
    }
}

struct SearchScreen: View {
    let api: BiliAPI
    let vault: CredentialVault
    @StateObject private var model: SearchModel
    @State private var selectedLiveRoom: LiveSearchRoom?

    let initialKeyword: String

    init(api: BiliAPI, vault: CredentialVault, initialKeyword: String = "") {
        self.api = api
        self.vault = vault
        self.initialKeyword = initialKeyword
        _model = StateObject(wrappedValue: SearchModel(api: api, initialKeyword: initialKeyword))
    }

    var body: some View {
        NavigationStack {
            ScrollView {
                LazyVStack(spacing: 16) {
                    categoryBar
                    filterBar
                    if model.category == 0 && !model.suggestions.isEmpty && model.results.isEmpty && !model.loading {
                        suggestionList
                    }
                    if !model.hasAnyResults && !model.loading {
                        HotSearchList(api: api) { term in
                            Task { await model.submit(term) }
                        }
                        searchHistory
                    }
                    categoryContent
                    if model.loadingMore { ProgressView().tint(BiliPalette.rose) }
                }
                .padding(14)
            }
            .navigationTitle("搜索")
            .task {
                if !initialKeyword.isEmpty && model.results.isEmpty && !model.loading {
                    await model.submit(initialKeyword)
                }
            }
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
            .sheet(item: $selectedLiveRoom) { room in
                LiveRoomScreen(room: room.asLiveRoom, api: api, vault: vault)
            }
        }
    }

    @ViewBuilder
    private var filterBar: some View {
        if !model.keyword.isEmpty {
            switch model.category {
            case 0: videoFilterBar
            case 1: userFilterBar
            case 3: articleFilterBar
            case 4: liveFilterBar
            default: EmptyView()
            }
        }
    }

    @ViewBuilder
    private var categoryContent: some View {
        if let error = model.errorMessage {
            FeedStateView(message: error) { Task { await model.submit() } }
        } else if model.category == 1 {
            userList
        } else if model.category == 2 {
            bangumiGrid
        } else if model.category == 3 {
            articleList
        } else if model.category == 4 {
            liveRoomList
        } else {
            resultsGrid
        }
    }

    private var userList: some View {
        VStack(spacing: 10) {
            ForEach(model.users) { user in
                NavigationLink {
                    SpaceScreen(mid: user.mid?.value ?? 0, api: api, vault: vault)
                } label: {
                    userRow(user)
                }
                .buttonStyle(.plain)
                .task { await model.loadMoreIfNeeded(user: user) }
            }
        }
    }

    private func userRow(_ user: SearchUser) -> some View {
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

    private var bangumiGrid: some View {
        LazyVGrid(columns: [GridItem(.adaptive(minimum: 150), spacing: 12)], spacing: 16) {
            ForEach(model.bangumi) { item in
                VStack(alignment: .leading, spacing: 6) {
                    PosterImage(url: item.cover, ratio: 3 / 4, cornerRadius: 12)
                    Text(item.title ?? "").font(.caption.weight(.semibold)).lineLimit(2)
                }
                .task { await model.loadMoreIfNeeded(bangumi: item) }
            }
        }
    }

    private var resultsGrid: some View {
        LazyVGrid(columns: [GridItem(.adaptive(minimum: 155), spacing: 12)], spacing: 16) {
            ForEach(model.results) { item in
                NavigationLink(value: item.bvid ?? "") { VideoCard(item: item) }
                    .buttonStyle(.plain)
                    .task { await model.loadMoreIfNeeded(item) }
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
            ForEach([(0, "视频"), (1, "UP主"), (2, "番剧"), (3, "专栏"), (4, "直播")], id: \.0) { tab in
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

    private static let videoOrders: [(String, String)] = [("totalrank", "综合排序"), ("pubdate", "最新发布"), ("click", "播放最多"), ("dm", "弹幕最多"), ("stow", "收藏最多"), ("scores", "评论最多"), ("attention", "喜欢最多")]
    private static let durations: [(Int, String)] = [(0, "全部时长"), (1, "10分钟以下"), (2, "10-30分钟"), (3, "30-60分钟"), (4, "60分钟以上")]
    private static let pubRanges: [(Int, String)] = [(0, "不限时间"), (1, "一天内"), (2, "一周内"), (3, "一月内"), (4, "一年内")]
    private static let upOrders: [(String, String)] = [("0", "默认排序"), ("fans", "粉丝数"), ("level", "用户等级")]
    private static let orderSorts: [(Int, String)] = [(0, "从高到低"), (1, "从低到高")]
    private static let userTypes: [(Int, String)] = [(0, "全部类型"), (1, "仅UP主"), (2, "普通用户"), (3, "认证用户")]
    private static let articleCategories: [(Int, String)] = [(0, "全部分区"), (1, "游戏"), (2, "动画"), (3, "生活"), (16, "轻小说"), (17, "科技"), (28, "影视"), (29, "兴趣")]
    private static let liveOrders: [(String, String)] = [("online", "人气直播"), ("live_time", "最新开播")]

    private func filterChip(_ title: String) -> some View {
        HStack(spacing: 4) {
            Text(title).font(.caption.weight(.semibold)).lineLimit(1)
            Image(systemName: "chevron.down").font(.system(size: 9, weight: .semibold))
        }
        .foregroundStyle(.primary)
        .padding(.horizontal, 10).padding(.vertical, 6)
        .background(.ultraThinMaterial, in: Capsule())
    }

    private var videoFilterBar: some View {
        HStack(spacing: 8) {
            Menu {
                ForEach(Self.videoOrders, id: \.0) { item in
                    Button {
                        model.order = item.0
                        Task { await model.reloadForFilter() }
                    } label: {
                        if model.order == item.0 { Label(item.1, systemImage: "checkmark") } else { Text(item.1) }
                    }
                }
            } label: {
                filterChip(Self.videoOrders.first(where: { $0.0 == model.order })?.1 ?? "综合排序")
            }
            Menu {
                ForEach(Self.durations, id: \.0) { item in
                    Button {
                        model.duration = item.0
                        Task { await model.reloadForFilter() }
                    } label: {
                        if model.duration == item.0 { Label(item.1, systemImage: "checkmark") } else { Text(item.1) }
                    }
                }
            } label: {
                filterChip(Self.durations.first(where: { $0.0 == model.duration })?.1 ?? "全部时长")
            }
            Menu {
                ForEach(Self.pubRanges, id: \.0) { item in
                    Button {
                        model.pubRange = item.0
                        Task { await model.reloadForFilter() }
                    } label: {
                        if model.pubRange == item.0 { Label(item.1, systemImage: "checkmark") } else { Text(item.1) }
                    }
                }
            } label: {
                filterChip(Self.pubRanges.first(where: { $0.0 == model.pubRange })?.1 ?? "不限时间")
            }
            Spacer(minLength: 0)
        }
    }

    private var userFilterBar: some View {
        HStack(spacing: 8) {
            Menu {
                ForEach(Self.upOrders, id: \.0) { item in
                    Button {
                        model.upOrder = item.0
                        Task { await model.reloadForFilter() }
                    } label: {
                        if model.upOrder == item.0 { Label(item.1, systemImage: "checkmark") } else { Text(item.1) }
                    }
                }
            } label: {
                filterChip(Self.upOrders.first(where: { $0.0 == model.upOrder })?.1 ?? "默认排序")
            }
            Menu {
                ForEach(Self.orderSorts, id: \.0) { item in
                    Button {
                        model.orderSort = item.0
                        Task { await model.reloadForFilter() }
                    } label: {
                        if model.orderSort == item.0 { Label(item.1, systemImage: "checkmark") } else { Text(item.1) }
                    }
                }
            } label: {
                filterChip(Self.orderSorts.first(where: { $0.0 == model.orderSort })?.1 ?? "从高到低")
            }
            Menu {
                ForEach(Self.userTypes, id: \.0) { item in
                    Button {
                        model.userType = item.0
                        Task { await model.reloadForFilter() }
                    } label: {
                        if model.userType == item.0 { Label(item.1, systemImage: "checkmark") } else { Text(item.1) }
                    }
                }
            } label: {
                filterChip(Self.userTypes.first(where: { $0.0 == model.userType })?.1 ?? "全部类型")
            }
            Spacer(minLength: 0)
        }
    }

    private var articleFilterBar: some View {
        HStack(spacing: 8) {
            Menu {
                ForEach(Self.videoOrders, id: \.0) { item in
                    Button {
                        model.order = item.0
                        Task { await model.reloadForFilter() }
                    } label: {
                        if model.order == item.0 { Label(item.1, systemImage: "checkmark") } else { Text(item.1) }
                    }
                }
            } label: {
                filterChip(Self.videoOrders.first(where: { $0.0 == model.order })?.1 ?? "综合排序")
            }
            Menu {
                ForEach(Self.articleCategories, id: \.0) { item in
                    Button {
                        model.articleCategory = item.0
                        Task { await model.reloadForFilter() }
                    } label: {
                        if model.articleCategory == item.0 { Label(item.1, systemImage: "checkmark") } else { Text(item.1) }
                    }
                }
            } label: {
                filterChip(Self.articleCategories.first(where: { $0.0 == model.articleCategory })?.1 ?? "全部分区")
            }
            Spacer(minLength: 0)
        }
    }

    private var liveFilterBar: some View {
        HStack(spacing: 8) {
            Menu {
                ForEach(Self.liveOrders, id: \.0) { item in
                    Button {
                        model.liveOrder = item.0
                        Task { await model.reloadForFilter() }
                    } label: {
                        if model.liveOrder == item.0 { Label(item.1, systemImage: "checkmark") } else { Text(item.1) }
                    }
                }
            } label: {
                filterChip(Self.liveOrders.first(where: { $0.0 == model.liveOrder })?.1 ?? "人气直播")
            }
            Spacer(minLength: 0)
        }
    }

    private var liveRoomList: some View {
        LazyVGrid(columns: [GridItem(.adaptive(minimum: 160), spacing: 12)], spacing: 16) {
            ForEach(model.liveRooms) { room in
                Button { selectedLiveRoom = room } label: { liveCard(room) }
                    .buttonStyle(.plain)
                    .task { if room.id == model.liveRooms.last?.id { await model.loadMore() } }
            }
        }
    }

    private func liveCard(_ room: LiveSearchRoom) -> some View {
        VStack(alignment: .leading, spacing: 6) {
            ZStack(alignment: .topLeading) {
                PosterImage(url: room.displayCover, ratio: 16 / 9, cornerRadius: 12)
                PillTag(text: room.isLiving ? "LIVE" : "未开播", tint: room.isLiving ? BiliPalette.rose : .secondary).padding(6)
            }
            Text(room.title ?? "直播间").font(.footnote.weight(.semibold)).lineLimit(2)
            HStack(spacing: 6) {
                Text(room.uname ?? "主播").font(.caption2).foregroundStyle(.secondary).lineLimit(1)
                Spacer()
                MetricText(symbol: "eye", value: compactCount(room.online?.value ?? 0))
            }
            Text(room.displayArea).font(.caption2).foregroundStyle(.secondary).lineLimit(1)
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
                FlowChips(items: model.history, onTap: { term in
                    Task { await model.submit(term) }
                }, onDelete: { term in
                    model.removeHistory(term)
                })
            }
        }
        .padding(.top, 20)
    }
}

struct FlowChips: View {
    let items: [String]
    let onTap: (String) -> Void
    var onDelete: ((String) -> Void)? = nil

    var body: some View {
        LazyVGrid(columns: [GridItem(.adaptive(minimum: 85), spacing: 8)], spacing: 8) {
            ForEach(items, id: \.self) { item in
                HStack(spacing: 4) {
                    Button { onTap(item) } label: {
                        Text(item).font(.caption).lineLimit(1)
                    }
                    .buttonStyle(.plain)
                    if let onDelete {
                        Button { onDelete(item) } label: {
                            Image(systemName: "xmark").font(.caption2).foregroundStyle(.secondary)
                        }
                        .buttonStyle(.plain)
                    }
                }
                .padding(.horizontal, 10).padding(.vertical, 7)
                .background(.ultraThinMaterial, in: Capsule())
            }
        }
    }
}
