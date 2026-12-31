import SwiftUI

@MainActor
final class BangumiModel: ObservableObject {
    @Published private(set) var items: [BangumiItem] = []
    @Published private(set) var timeline: [TimelineDay] = []
    @Published var selectedDay = 0
    @Published private(set) var loading = false
    @Published private(set) var errorMessage: String?
    @Published private(set) var indexLoading = false
    @Published private(set) var indexError: String?
    @Published private(set) var indexFilters: [BangumiIndexConditionFilter] = []
    @Published private(set) var indexOrders: [BangumiIndexConditionOrder] = []
    @Published var indexSeasonType = 1
    @Published var indexOrder = 3
    @Published var selectedFilters: [String: String] = [:]
    private var indexPage = 1
    private var indexHasMore = true
    @Published private(set) var followed: [FollowBangumiItem] = []
    @Published private(set) var followLoading = false
    @Published private(set) var followError: String?
    @Published private(set) var followLoaded = false
    @Published var followType = 1
    @Published private(set) var followStats = MyFollowStats()
    var followStatsDetail: MyFollowStatsDetail { MyFollowStatsDetailPolicy.build(stats: followStats, currentType: followType, loadedCount: followed.count) }
    private var followPage = 1
    private var followHasMore = true
    private let api: BiliAPI
    private let vault: CredentialVault
    init(api: BiliAPI, vault: CredentialVault) {
        self.api = api
        self.vault = vault
    }

    /// 我的追番（上游 getMyFollowBangumi）
    func loadFollowed(reset: Bool = false) async {
        guard vault.isLoggedIn, let mid = vault.profile?.mid else {
            followError = "登录后查看我的追番"
            return
        }
        guard !followLoading else { return }
        if reset { followPage = 1; followHasMore = true; followed = [] }
        else if !followHasMore { return }
        followLoading = true
        followError = nil
        do {
            let data = try await api.myFollowBangumi(vmid: mid, type: followType, page: followPage, pageSize: 30)
            let items = data.list ?? []
            if reset { followed = items } else {
                let existing = Set(followed.map { $0.id })
                followed.append(contentsOf: items.filter { !existing.contains($0.id) })
            }
            let total = data.total?.value ?? 0
            followStats = followStats.updating(type: followType, total: total)
            let ps = data.ps?.value ?? 30
            followHasMore = items.isEmpty ? false : (total > 0 ? followPage * ps < total : items.count >= ps)
            if followHasMore { followPage += 1 }
            followLoaded = true
        } catch {
            followError = error.localizedDescription
        }
        followLoading = false
    }

    func load() async {
        loading = true
        errorMessage = nil
        timeline = (try? await api.bangumiTimeline()) ?? []
        let weekday = Calendar.current.component(.weekday, from: Date())
        let biliWeekday = weekday == 1 ? 7 : weekday - 1
        if let idx = timeline.firstIndex(where: { $0.dayOfWeek?.value == biliWeekday }) {
            selectedDay = idx
        } else if !timeline.isEmpty {
            selectedDay = min(selectedDay, timeline.count - 1)
        }
        await loadConditionIfNeeded()
        await loadIndex(reset: true)
        loading = false
    }

    /// 加载番剧索引筛选条件（按 season_type）
    func loadConditionIfNeeded() async {
        guard indexFilters.isEmpty && indexOrders.isEmpty else { return }
        if let cond = try? await api.bangumiIndexCondition(seasonType: indexSeasonType) {
            indexFilters = cond.filter ?? []
            indexOrders = cond.order ?? []
        }
    }

    /// 番剧索引分页（筛选条件 + 排序）
    func loadIndex(reset: Bool = false) async {
        guard !indexLoading else { return }
        if reset { indexPage = 1; indexHasMore = true }
        else if !indexHasMore { return }
        indexLoading = true
        indexError = nil
        do {
            let data = try await api.bangumiIndex(page: indexPage, seasonType: indexSeasonType, order: indexOrder, filters: selectedFilters)
            let list = data.list ?? []
            if reset {
                items = list
            } else {
                let existing = Set(items.compactMap { $0.id })
                items.append(contentsOf: list.filter { !existing.contains($0.id) })
            }
            indexHasMore = data.hasMore && !list.isEmpty
            indexPage += 1
        } catch {
            indexError = error.localizedDescription
        }
        indexLoading = false
    }

    func selectIndexSeasonType(_ type: Int) async {
        guard type != indexSeasonType else { return }
        indexSeasonType = type
        indexOrder = 3
        selectedFilters = [:]
        indexFilters = []
        indexOrders = []
        await loadConditionIfNeeded()
        await loadIndex(reset: true)
    }

    func selectIndexOrder(_ order: Int) async {
        guard order != indexOrder else { return }
        indexOrder = order
        await loadIndex(reset: true)
    }

    func selectFilter(field: String, keyword: String) async {
        if keyword.isEmpty { selectedFilters.removeValue(forKey: field) } else { selectedFilters[field] = keyword }
        await loadIndex(reset: true)
    }

    var currentDay: TimelineDay? {
        timeline.indices.contains(selectedDay) ? timeline[selectedDay] : nil
    }
}

struct BangumiScreen: View {
    let api: BiliAPI
    let vault: CredentialVault
    @StateObject private var model: BangumiModel
    @State private var mode = 0

    init(api: BiliAPI, vault: CredentialVault) {
        self.api = api
        self.vault = vault
        _model = StateObject(wrappedValue: BangumiModel(api: api, vault: vault))
    }

    var body: some View {
        NavigationStack {
            ScrollView {
                LazyVStack(spacing: 14) {
                    Picker("番剧模式", selection: $mode) {
                        Text("新番索引").tag(0)
                        Text("我的追番").tag(1)
                    }
                    .pickerStyle(.segmented)
                    .padding(.horizontal, 14)
                    if mode == 0 {
                        indexFilterBar
                        if !model.timeline.isEmpty { timelineSection }
                        if let error = model.errorMessage ?? model.indexError, model.items.isEmpty {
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
                                    .onAppear {
                                        if item.id == model.items.last?.id {
                                            Task { await model.loadIndex() }
                                        }
                                    }
                                }
                            }
                            .padding(.horizontal, 14)
                            if model.indexLoading {
                                ProgressView().tint(BiliPalette.rose).padding(.vertical, 8)
                            } else if let error = model.indexError {
                                Text(error).font(.caption2).foregroundStyle(.secondary)
                            }
                        }
                    } else {
                        followedContent
                    }
                }
                .padding(.bottom, 20)
            }
            .navigationTitle("番剧")
            .refreshable { await model.load() }
            .task { if model.items.isEmpty { await model.load() } }
            .task(id: mode) {
                if mode == 1 && !model.followLoaded && !model.followLoading {
                    await model.loadFollowed(reset: true)
                }
            }
            .overlay { if model.loading && model.items.isEmpty { ProgressView().tint(BiliPalette.rose) } }
            .navigationDestination(for: Int.self) { seasonID in
                BangumiDetailScreen(seasonID: seasonID, api: api, vault: vault)
            }
        }
    }

    private var indexFilterBar: some View {
        ScrollView(.horizontal, showsIndicators: false) {
            HStack(spacing: 8) {
                ForEach([(1, "番剧"), (2, "电影"), (3, "纪录片"), (4, "国创"), (5, "电视剧"), (7, "综艺")], id: \.0) { item in
                    Button {
                        Task { await model.selectIndexSeasonType(item.0) }
                    } label: {
                        Text(item.1).font(.caption.weight(.semibold))
                            .foregroundStyle(model.indexSeasonType == item.0 ? .white : .primary)
                            .padding(.horizontal, 12).padding(.vertical, 6)
                            .background {
                                if model.indexSeasonType == item.0 { Capsule().fill(BiliPalette.rose) }
                                else { Capsule().fill(.ultraThinMaterial) }
                            }
                    }
                    .buttonStyle(.plain)
                }
                Menu {
                    ForEach(model.indexOrders) { order in
                        Button {
                            Task { await model.selectIndexOrder(order.sortValue) }
                        } label: {
                            if model.indexOrder == order.sortValue {
                                Label(order.name ?? "排序", systemImage: "checkmark")
                            } else {
                                Text(order.name ?? "排序")
                            }
                        }
                    }
                    if model.indexOrders.isEmpty {
                        Button("综合排序") { Task { await model.selectIndexOrder(3) } }
                        Button("最多播放") { Task { await model.selectIndexOrder(2) } }
                    }
                } label: {
                    filterChipLabel(indexOrderName)
                }
                ForEach(model.indexFilters) { filter in
                    if let field = filter.field {
                        Menu {
                            Button("全部") { Task { await model.selectFilter(field: field, keyword: "") } }
                            ForEach(filter.values ?? []) { value in
                                if let keyword = value.keyword {
                                    Button {
                                        Task { await model.selectFilter(field: field, keyword: keyword) }
                                    } label: {
                                        if model.selectedFilters[field] == keyword {
                                            Label(value.name ?? keyword, systemImage: "checkmark")
                                        } else {
                                            Text(value.name ?? keyword)
                                        }
                                    }
                                }
                            }
                        } label: {
                            filterChipLabel(selectedFilterName(filter) ?? filter.name ?? "筛选")
                        }
                    }
                }
            }
            .padding(.horizontal, 14)
        }
    }

    private var indexOrderName: String {
        if let found = model.indexOrders.first(where: { $0.sortValue == model.indexOrder }), let name = found.name, !name.isEmpty {
            return name
        }
        return model.indexOrder == 2 ? "最多播放" : "综合排序"
    }

    private func selectedFilterName(_ filter: BangumiIndexConditionFilter) -> String? {
        guard let field = filter.field, let keyword = model.selectedFilters[field],
              let value = filter.values?.first(where: { $0.keyword == keyword }) else { return nil }
        return value.name ?? keyword
    }

    private func filterChipLabel(_ title: String) -> some View {
        HStack(spacing: 3) {
            Text(title).font(.caption.weight(.semibold))
            Image(systemName: "chevron.down").font(.caption2)
        }
        .foregroundStyle(BiliPalette.rose)
        .padding(.horizontal, 10).padding(.vertical, 6)
        .background(.ultraThinMaterial, in: Capsule())
    }

    @ViewBuilder
    private var followedContent: some View {
        Picker("我的追番类型", selection: Binding(
            get: { model.followType },
            set: { newValue in
                guard newValue != model.followType else { return }
                model.followType = newValue
                Task { await model.loadFollowed(reset: true) }
            }
        )) {
            Text("追番").tag(1)
            Text("追剧").tag(2)
        }
        .pickerStyle(.segmented)
        .padding(.horizontal, 14)
        if vault.isLoggedIn && model.followStatsDetail.currentTypeTotal > 0 {
            let detail = model.followStatsDetail
            Text("已加载 \(detail.loadedCount) / \(detail.currentTypeTotal)")
                .font(.caption2)
                .foregroundStyle(.secondary)
                .frame(maxWidth: .infinity, alignment: .leading)
                .padding(.horizontal, 14)
        }
        if !vault.isLoggedIn {
            FeedStateView(message: "登录后查看我的追番", retry: nil)
        } else if model.followLoading && model.followed.isEmpty {
            ProgressView().tint(BiliPalette.rose).padding(.top, 50)
        } else if let error = model.followError, model.followed.isEmpty {
            FeedStateView(message: error) { Task { await model.loadFollowed(reset: true) } }
        } else if model.followed.isEmpty {
            FeedStateView(message: model.followType == 2 ? "还没有追剧，去新番索引看看吧" : "还没有追番，去新番索引看看吧", retry: nil)
        } else {
            LazyVGrid(columns: [GridItem(.adaptive(minimum: 150), spacing: 14)], spacing: 20) {
                ForEach(model.followed) { item in
                    NavigationLink(value: item.id) {
                        followedCard(item)
                    }
                    .buttonStyle(.plain)
                    .task {
                        if item.id == model.followed.last?.id { await model.loadFollowed() }
                    }
                }
            }
            .padding(.horizontal, 14)
            if model.followLoading { ProgressView().tint(BiliPalette.rose).padding(.vertical, 8) }
        }
    }

    private func followedCard(_ item: FollowBangumiItem) -> some View {
        VStack(alignment: .leading, spacing: 7) {
            PosterImage(url: item.displayCover, ratio: 3 / 4, cornerRadius: 14)
            Text(item.title ?? "").font(.subheadline.weight(.semibold)).lineLimit(2)
            HStack(spacing: 6) {
                if let badge = item.badge, !badge.isEmpty {
                    PillTag(text: badge, tint: BiliPalette.rose)
                }
                if let progress = item.progress, !progress.isEmpty {
                    Text(progress).font(.caption2).foregroundStyle(.secondary).lineLimit(1)
                } else if let total = item.total?.value, total > 0 {
                    Text("全 \(total) 话").font(.caption2).foregroundStyle(.secondary)
                }
            }
        }
    }

    private var timelineSection: some View {
        VStack(alignment: .leading, spacing: 10) {
            HStack(spacing: 6) {
                Image(systemName: "calendar").foregroundStyle(BiliPalette.rose)
                Text("新番时间表").font(.subheadline.weight(.bold))
                Spacer()
            }
            ScrollView(.horizontal, showsIndicators: false) {
                HStack(spacing: 8) {
                    ForEach(Array(model.timeline.enumerated()), id: \.element.id) { index, day in
                        let active = index == model.selectedDay
                        Button { model.selectedDay = index } label: {
                            Text(dayLabel(day))
                                .font(.caption.weight(.semibold))
                                .foregroundStyle(active ? .white : .primary)
                                .padding(.horizontal, 12).padding(.vertical, 6)
                                .background {
                                    if active { Capsule().fill(BiliPalette.rose) }
                                    else { Capsule().fill(.ultraThinMaterial) }
                                }
                        }
                        .buttonStyle(.plain)
                    }
                }
            }
            if let day = model.currentDay {
                ScrollView(.horizontal, showsIndicators: false) {
                    HStack(alignment: .top, spacing: 10) {
                        ForEach(day.episodes ?? []) { ep in
                            NavigationLink(value: ep.seasonId?.value ?? 0) {
                                VStack(alignment: .leading, spacing: 4) {
                                    PosterImage(url: ep.cover, ratio: 3 / 4, cornerRadius: 10).frame(width: 96)
                                    Text(ep.title ?? "").font(.caption2).lineLimit(2).frame(width: 96, alignment: .leading)
                                    if let index = ep.pubIndex {
                                        Text("更新至 \(index)").font(.caption2).foregroundStyle(BiliPalette.rose)
                                    }
                                }
                            }
                            .buttonStyle(.plain)
                        }
                    }
                }
            }
        }
        .padding(12)
        .glassSurface(radius: 16)
        .padding(.horizontal, 14)
        .padding(.top, 8)
    }

    private func dayLabel(_ day: TimelineDay) -> String {
        guard let date = day.date, date.count >= 10 else { return day.date ?? "" }
        return String(date.suffix(5))
    }
}