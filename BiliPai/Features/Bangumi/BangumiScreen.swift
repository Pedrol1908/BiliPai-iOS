import SwiftUI

@MainActor
final class BangumiModel: ObservableObject {
    @Published private(set) var items: [BangumiItem] = []
    @Published private(set) var timeline: [TimelineDay] = []
    @Published var selectedDay = 0
    @Published private(set) var loading = false
    @Published private(set) var errorMessage: String?
    @Published private(set) var followed: [FollowBangumiItem] = []
    @Published private(set) var followLoading = false
    @Published private(set) var followError: String?
    @Published private(set) var followLoaded = false
    @Published var followType = 1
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
        do {
            items = try await api.bangumi()
            timeline = (try? await api.bangumiTimeline()) ?? []
            let weekday = Calendar.current.component(.weekday, from: Date())
            let biliWeekday = weekday == 1 ? 7 : weekday - 1
            if let idx = timeline.firstIndex(where: { $0.day_of_week?.value == biliWeekday }) {
                selectedDay = idx
            } else if !timeline.isEmpty {
                selectedDay = min(selectedDay, timeline.count - 1)
            }
        } catch { errorMessage = error.localizedDescription }
        loading = false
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
                        if !model.timeline.isEmpty { timelineSection }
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
                            .padding(.horizontal, 14)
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
                            NavigationLink(value: ep.season_id?.value ?? 0) {
                                VStack(alignment: .leading, spacing: 4) {
                                    PosterImage(url: ep.cover, ratio: 3 / 4, cornerRadius: 10).frame(width: 96)
                                    Text(ep.title ?? "").font(.caption2).lineLimit(2).frame(width: 96, alignment: .leading)
                                    if let index = ep.pub_index {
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