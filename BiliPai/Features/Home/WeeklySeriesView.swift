import SwiftUI

/// 每周必看（适配上游 WeeklySeriesScreen / WeeklySeriesViewModel）
@MainActor
final class WeeklySeriesModel: ObservableObject {
    @Published var number: Int?
    @Published var periods: [PopularSeriesPeriod] = []
    @Published var videos: [FeedItem] = []
    @Published var label = ""
    @Published var subject = ""
    @Published var reminder = ""
    @Published private(set) var loading = false
    @Published private(set) var errorMessage: String?
    private let api: BiliAPI

    init(api: BiliAPI) { self.api = api }

    func load(initialNumber: Int? = nil) async {
        loading = true
        errorMessage = nil
        do {
            if periods.isEmpty { periods = try await api.weeklySeriesList() }
            let maxNumber = periods.compactMap { $0.number?.value }.max() ?? 0
            let target = (initialNumber.flatMap { $0 > 0 ? $0 : nil }) ?? maxNumber
            guard target > 0 else { errorMessage = "暂无每周必看"; loading = false; return }
            number = target
            try await loadVideos(number: target)
        } catch {
            errorMessage = error.localizedDescription
        }
        loading = false
    }

    func select(_ selected: Int) async {
        guard selected > 0, selected != number else { return }
        number = selected
        loading = true
        errorMessage = nil
        do { try await loadVideos(number: selected) }
        catch { errorMessage = error.localizedDescription }
        loading = false
    }

    private func loadVideos(number: Int) async throws {
        let data = try await api.weeklySeriesOne(number: number)
        videos = (data.list ?? []).filter { !($0.bvid ?? "").isEmpty }
        label = data.config?.label ?? ""
        subject = data.config?.subject ?? data.config?.name ?? ""
        reminder = data.reminder ?? ""
    }
}

struct WeeklySeriesView: View {
    let api: BiliAPI
    let vault: CredentialVault
    @StateObject private var model: WeeklySeriesModel
    @State private var showPeriods = false
    private let initialNumber: Int?

    init(api: BiliAPI, vault: CredentialVault, initialNumber: Int? = nil) {
        self.api = api
        self.vault = vault
        self.initialNumber = initialNumber
        _model = StateObject(wrappedValue: WeeklySeriesModel(api: api))
    }

    var body: some View {
        ScrollView {
            LazyVStack(alignment: .leading, spacing: 12) {
                HStack(spacing: 10) {
                    VStack(alignment: .leading, spacing: 2) {
                        Text(model.number.map { "第 \($0) 期" } ?? "每周必看").font(.title3.weight(.bold))
                        if !model.subject.isEmpty { Text(model.subject).font(.caption).foregroundStyle(.secondary) }
                    }
                    Spacer()
                    Button { showPeriods = true } label: {
                        Label("选择期数", systemImage: "list.number")
                            .font(.caption.weight(.semibold))
                    }
                    .buttonStyle(.bordered)
                    .tint(BiliPalette.rose)
                }
                if !model.reminder.isEmpty {
                    Text(model.reminder).font(.caption).foregroundStyle(.secondary)
                }
                if model.loading && model.videos.isEmpty {
                    ProgressView().tint(BiliPalette.rose).frame(maxWidth: .infinity).padding(.top, 60)
                } else if let error = model.errorMessage, model.videos.isEmpty {
                    FeedStateView(message: error) { Task { await model.load(initialNumber: initialNumber) } }
                } else if model.videos.isEmpty {
                    FeedStateView(message: "本期暂无视频", retry: nil)
                } else {
                    LazyVGrid(columns: [GridItem(.adaptive(minimum: 155), spacing: 12)], spacing: 14) {
                        ForEach(model.videos) { item in
                            if let bvid = item.bvid, !bvid.isEmpty {
                                NavigationLink {
                                    VideoDetailView(bvid: bvid, api: api, vault: vault)
                                } label: {
                                    WeeklyVideoCard(item: item)
                                }
                                .buttonStyle(.plain)
                            }
                        }
                    }
                    if !model.label.isEmpty {
                        Text(model.label).font(.caption).foregroundStyle(.secondary)
                    }
                }
            }
            .padding(14)
        }
        .navigationTitle("每周必看")
        .navigationBarTitleDisplayMode(.inline)
        .task { if model.periods.isEmpty && model.videos.isEmpty { await model.load(initialNumber: initialNumber) } }
        .sheet(isPresented: $showPeriods) {
            NavigationStack {
                List {
                    if model.periods.isEmpty {
                        Text("暂无期数").font(.caption).foregroundStyle(.secondary)
                    } else {
                        ForEach(model.periods) { period in
                            Button {
                                showPeriods = false
                                if let value = period.number?.value { Task { await model.select(value) } }
                            } label: {
                                HStack {
                                    VStack(alignment: .leading, spacing: 2) {
                                        Text(period.name?.isEmpty == false ? (period.name ?? "") : "第 \(period.number?.value ?? 0) 期")
                                            .font(.subheadline.weight(.semibold))
                                        if let subject = period.subject, !subject.isEmpty {
                                            Text(subject).font(.caption).foregroundStyle(.secondary)
                                        }
                                    }
                                    Spacer()
                                    if period.number?.value == model.number {
                                        Image(systemName: "checkmark").foregroundStyle(BiliPalette.rose)
                                    }
                                }
                            }
                            .buttonStyle(.plain)
                        }
                    }
                }
                .navigationTitle("选择期数")
                .navigationBarTitleDisplayMode(.inline)
                .toolbar { ToolbarItem(placement: .topBarTrailing) { Button("完成") { showPeriods = false } } }
            }
        }
    }
}

struct WeeklyVideoCard: View {
    let item: FeedItem

    var body: some View {
        VStack(alignment: .leading, spacing: 6) {
            PosterImage(url: item.pic, ratio: 16 / 9, cornerRadius: 10)
            Text(item.title ?? "视频").font(.footnote.weight(.semibold)).lineLimit(2)
            HStack(spacing: 4) {
                Text(item.owner?.name ?? "").font(.caption2).foregroundStyle(.secondary).lineLimit(1)
                Spacer()
                if let duration = item.duration?.value, duration > 0 {
                    Text(String(format: "%d:%02d", duration / 60, duration % 60))
                        .font(.caption2).foregroundStyle(.secondary)
                }
            }
        }
    }
}
