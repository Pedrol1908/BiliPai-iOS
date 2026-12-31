import SwiftUI

@MainActor
final class SpaceCollectionsModel: ObservableObject {
    @Published private(set) var seasons: [SeasonItem] = []
    @Published private(set) var series: [SeriesItem] = []
    @Published private(set) var loading = false
    @Published private(set) var loaded = false
    @Published private(set) var errorMessage: String?
    private let api: BiliAPI
    private let mid: Int

    init(api: BiliAPI, mid: Int) { self.api = api; self.mid = mid }

    func load() async {
        guard !loading else { return }
        loading = true
        errorMessage = nil
        do {
            let items = try await api.spaceSeasonsSeries(mid: mid)
            seasons = items.seasonsList ?? []
            series = items.seriesList ?? []
            loaded = true
        } catch {
            errorMessage = error.localizedDescription
        }
        loading = false
    }
}

/// UP主合集与系列列表
struct SpaceCollectionsView: View {
    let mid: Int
    let api: BiliAPI
    let vault: CredentialVault
    @StateObject private var model: SpaceCollectionsModel
    @State private var query = ""

    private var trimmedQuery: String { query.trimmingCharacters(in: .whitespacesAndNewlines) }

    private var filteredSeasons: [SeasonItem] {
        let q = trimmedQuery
        guard !q.isEmpty else { return model.seasons }
        return model.seasons.filter { ($0.meta?.name ?? "").localizedCaseInsensitiveContains(q) || ($0.meta?.description ?? "").localizedCaseInsensitiveContains(q) }
    }

    private var filteredSeries: [SeriesItem] {
        let q = trimmedQuery
        guard !q.isEmpty else { return model.series }
        return model.series.filter { ($0.meta?.name ?? "").localizedCaseInsensitiveContains(q) || ($0.meta?.description ?? "").localizedCaseInsensitiveContains(q) }
    }

    init(mid: Int, api: BiliAPI, vault: CredentialVault) {
        self.mid = mid
        self.api = api
        self.vault = vault
        _model = StateObject(wrappedValue: SpaceCollectionsModel(api: api, mid: mid))
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            if model.loading && !model.loaded {
                ProgressView().tint(BiliPalette.rose).padding(.top, 40).frame(maxWidth: .infinity)
            } else if let error = model.errorMessage, !model.loaded {
                FeedStateView(message: error) { Task { await model.load() } }
            } else if model.seasons.isEmpty && model.series.isEmpty {
                Text("暂无合集或系列").font(.footnote).foregroundStyle(.secondary).padding(.top, 20).frame(maxWidth: .infinity)
            } else {
                HStack(spacing: 8) {
                    Image(systemName: "magnifyingglass").font(.caption).foregroundStyle(.secondary)
                    TextField("搜索合集或系列", text: $query).font(.caption)
                    if !query.isEmpty {
                        Button { query = "" } label: { Image(systemName: "xmark.circle.fill").font(.caption).foregroundStyle(.secondary) }.buttonStyle(.plain)
                    }
                }
                .padding(.horizontal, 10).padding(.vertical, 6)
                .background(.ultraThinMaterial, in: Capsule())
                if filteredSeasons.isEmpty && filteredSeries.isEmpty && !trimmedQuery.isEmpty {
                    Text("没有匹配的合集或系列").font(.footnote).foregroundStyle(.secondary).padding(.top, 20).frame(maxWidth: .infinity)
                }
                if !filteredSeasons.isEmpty {
                    Text("合集").font(.subheadline.weight(.bold))
                    ForEach(filteredSeasons) { season in
                        NavigationLink {
                            SpaceArchivesScreen(mid: mid, collectionID: season.meta?.seasonId?.value ?? 0, title: season.meta?.name ?? "合集", isSeries: false, api: api, vault: vault)
                        } label: {
                            collectionRow(title: season.meta?.name ?? "合集", cover: season.meta?.cover ?? "", total: season.meta?.total?.value ?? 0, subtitle: season.meta?.description ?? "")
                        }
                        .buttonStyle(.plain)
                    }
                }
                if !filteredSeries.isEmpty {
                    Text("系列").font(.subheadline.weight(.bold))
                    ForEach(filteredSeries) { item in
                        NavigationLink {
                            SpaceArchivesScreen(mid: mid, collectionID: item.meta?.seriesId?.value ?? 0, title: item.meta?.name ?? "系列", isSeries: true, api: api, vault: vault)
                        } label: {
                            collectionRow(title: item.meta?.name ?? "系列", cover: item.meta?.cover ?? "", total: item.meta?.total?.value ?? 0, subtitle: item.meta?.description ?? "")
                        }
                        .buttonStyle(.plain)
                    }
                }
            }
        }
        .task {
            if !model.loaded && !model.loading { await model.load() }
        }
    }

    private func collectionRow(title: String, cover: String, total: Int, subtitle: String) -> some View {
        HStack(spacing: 10) {
            PosterImage(url: cover, ratio: 16 / 9, cornerRadius: 10).frame(width: 112)
            VStack(alignment: .leading, spacing: 4) {
                Text(title).font(.subheadline.weight(.semibold)).lineLimit(2)
                if !subtitle.isEmpty {
                    Text(subtitle).font(.caption2).foregroundStyle(.secondary).lineLimit(2)
                }
                Text("\(total) 个视频").font(.caption2).foregroundStyle(.secondary)
            }
            Spacer(minLength: 0)
            Image(systemName: "chevron.right").font(.caption2).foregroundStyle(.secondary)
        }
        .padding(10)
        .frame(maxWidth: .infinity, alignment: .leading)
        .glassSurface(radius: 14)
    }
}

@MainActor
final class SpaceArchivesModel: ObservableObject {
    @Published private(set) var items: [SeasonArchiveItem] = []
    @Published private(set) var loading = false
    @Published private(set) var errorMessage: String?
    private let api: BiliAPI
    private let mid: Int
    private let collectionID: Int
    private let isSeries: Bool

    init(api: BiliAPI, mid: Int, collectionID: Int, isSeries: Bool) {
        self.api = api
        self.mid = mid
        self.collectionID = collectionID
        self.isSeries = isSeries
    }

    func load() async {
        guard !loading else { return }
        guard collectionID > 0 else { errorMessage = "缺少合集编号"; return }
        loading = true
        errorMessage = nil
        do {
            if isSeries {
                items = try await api.spaceSeriesArchives(mid: mid, seriesID: collectionID)
            } else {
                items = try await api.spaceSeasonArchives(mid: mid, seasonID: collectionID)
            }
        } catch {
            errorMessage = error.localizedDescription
        }
        loading = false
    }
}

/// 合集/系列内视频列表
struct SpaceArchivesScreen: View {
    let mid: Int
    let collectionID: Int
    let title: String
    let isSeries: Bool
    let api: BiliAPI
    let vault: CredentialVault
    @StateObject private var model: SpaceArchivesModel
    @State private var query = ""

    private var filteredItems: [SeasonArchiveItem] {
        let q = query.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !q.isEmpty else { return model.items }
        return model.items.filter { item in
            (item.title ?? "").localizedCaseInsensitiveContains(q) || (item.author ?? "").localizedCaseInsensitiveContains(q)
        }
    }

    init(mid: Int, collectionID: Int, title: String, isSeries: Bool, api: BiliAPI, vault: CredentialVault) {
        self.mid = mid
        self.collectionID = collectionID
        self.title = title
        self.isSeries = isSeries
        self.api = api
        self.vault = vault
        _model = StateObject(wrappedValue: SpaceArchivesModel(api: api, mid: mid, collectionID: collectionID, isSeries: isSeries))
    }

    var body: some View {
        ScrollView {
            LazyVStack(spacing: 10) {
                if model.loading && model.items.isEmpty {
                    ProgressView().tint(BiliPalette.rose).padding(.top, 60)
                } else if let error = model.errorMessage, model.items.isEmpty {
                    FeedStateView(message: error) { Task { await model.load() } }
                } else if model.items.isEmpty {
                    FeedStateView(message: "该合集暂无视频", retry: nil)
                } else {
                    HStack(spacing: 8) {
                        Image(systemName: "magnifyingglass").font(.caption).foregroundStyle(.secondary)
                        TextField("搜索合集内视频", text: $query).font(.caption)
                        if !query.isEmpty {
                            Button { query = "" } label: { Image(systemName: "xmark.circle.fill").font(.caption).foregroundStyle(.secondary) }.buttonStyle(.plain)
                        }
                    }
                    .padding(.horizontal, 10).padding(.vertical, 6)
                    .background(.ultraThinMaterial, in: Capsule())
                    if filteredItems.isEmpty {
                        Text("没有匹配的视频").font(.footnote).foregroundStyle(.secondary).padding(.top, 20)
                    } else {
                        ForEach(filteredItems) { item in
                            archiveRow(item)
                        }
                    }
                }
            }
            .padding(14)
        }
        .navigationTitle(title)
        .navigationBarTitleDisplayMode(.inline)
        .task { if model.items.isEmpty && !model.loading { await model.load() } }
    }

    @ViewBuilder
    private func archiveRow(_ item: SeasonArchiveItem) -> some View {
        if let bvid = item.bvid, !bvid.isEmpty {
            NavigationLink {
                VideoDetailView(bvid: bvid, api: api, vault: vault)
            } label: {
                archiveCard(item)
            }
            .buttonStyle(.plain)
        } else {
            archiveCard(item)
        }
    }

    private func archiveCard(_ item: SeasonArchiveItem) -> some View {
        HStack(spacing: 10) {
            PosterImage(url: item.pic, ratio: 16 / 9, cornerRadius: 10).frame(width: 120)
            VStack(alignment: .leading, spacing: 4) {
                Text(item.title ?? "").font(.footnote.weight(.semibold)).lineLimit(2)
                if let author = item.author, !author.isEmpty {
                    Text(author).font(.caption2).foregroundStyle(.secondary).lineLimit(1)
                }
                HStack(spacing: 8) {
                    if let view = item.stat?.view?.value { MetricText(symbol: "play", value: compactCount(view)) }
                    if let d = item.duration?.value { Text(Self.durationText(d)).font(.caption2).foregroundStyle(.secondary) }
                }
            }
            Spacer(minLength: 0)
        }
        .padding(8)
        .glassSurface(radius: 12)
    }

    private static func durationText(_ seconds: Int) -> String {
        let total = max(0, seconds)
        if total >= 3600 { return String(format: "%d:%02d:%02d", total / 3600, (total % 3600) / 60, total % 60) }
        return String(format: "%d:%02d", total / 60, total % 60)
    }
}
