import SwiftUI

@MainActor
final class BangumiModel: ObservableObject {
    @Published private(set) var items: [BangumiItem] = []
    @Published private(set) var timeline: [TimelineDay] = []
    @Published var selectedDay = 0
    @Published private(set) var loading = false
    @Published private(set) var errorMessage: String?
    private let api: BiliAPI
    init(api: BiliAPI) { self.api = api }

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

    init(api: BiliAPI, vault: CredentialVault) {
        self.api = api
        self.vault = vault
        _model = StateObject(wrappedValue: BangumiModel(api: api))
    }

    var body: some View {
        NavigationStack {
            ScrollView {
                LazyVStack(spacing: 14) {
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
                }
                .padding(.bottom, 20)
            }
            .navigationTitle("番剧")
            .refreshable { await model.load() }
            .task { if model.items.isEmpty { await model.load() } }
            .overlay { if model.loading && model.items.isEmpty { ProgressView().tint(BiliPalette.rose) } }
            .navigationDestination(for: Int.self) { seasonID in
                BangumiDetailScreen(seasonID: seasonID, api: api, vault: vault)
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