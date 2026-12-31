import SwiftUI

struct RecapAuthor: Identifiable {
    let name: String
    let count: Int
    var id: String { name }
}

@MainActor
final class PersonalRecapModel: ObservableObject {
    @Published private(set) var entries: [HistoryEntry] = []
    @Published private(set) var loading = false
    @Published private(set) var errorMessage: String?
    private let api: BiliAPI

    init(api: BiliAPI) { self.api = api }

    func load() async {
        loading = true
        errorMessage = nil
        do { entries = try await api.history() }
        catch { errorMessage = error.localizedDescription }
        loading = false
    }

    var totalCount: Int { entries.count }

    var totalSeconds: Int {
        entries.reduce(0) { $0 + ($1.duration?.value ?? 0) }
    }

    var longest: HistoryEntry? {
        entries.max { ($0.duration?.value ?? 0) < ($1.duration?.value ?? 0) }
    }

    var topAuthors: [RecapAuthor] {
        let names = entries.compactMap { entry -> String? in
            guard let name = entry.displayAuthor, !name.isEmpty else { return nil }
            return name
        }
        let counts = Dictionary(grouping: names, by: { $0 }).map { RecapAuthor(name: $0.key, count: $0.value.count) }
        return Array(counts.sorted { $0.count > $1.count }.prefix(5))
    }

    var summaryText: String {
        var lines = ["我的 BiliPai 观看回顾"]
        lines.append("观看视频：\(totalCount) 个")
        lines.append("累计观看时长：\(Self.durationText(totalSeconds))")
        if let longest, let title = longest.title, !title.isEmpty {
            lines.append("最长观看：《\(title)》\(Self.durationText(longest.duration?.value ?? 0))")
        }
        if !topAuthors.isEmpty {
            lines.append("常看 UP 主：\(topAuthors.map { "\($0.name)（\($0.count) 次）" }.joined(separator: "、"))")
        }
        return lines.joined(separator: "\n")
    }

    nonisolated static func durationText(_ seconds: Int) -> String {
        let total = max(0, seconds)
        if total >= 3600 { return String(format: "%d 小时 %d 分钟", total / 3600, (total % 3600) / 60) }
        return String(format: "%d 分钟", total / 60)
    }
}

/// 观看回顾（对齐上游 PersonalRecapScreen / PersonalRecapShareSheet 的本地统计版）
struct PersonalRecapView: View {
    let api: BiliAPI
    @StateObject private var model: PersonalRecapModel
    @State private var showShare = false

    init(api: BiliAPI) {
        self.api = api
        _model = StateObject(wrappedValue: PersonalRecapModel(api: api))
    }

    var body: some View {
        ScrollView {
            if model.loading && model.entries.isEmpty {
                ProgressView().tint(BiliPalette.rose).padding(.top, 60)
            } else if let error = model.errorMessage, model.entries.isEmpty {
                FeedStateView(message: error) { Task { await model.load() } }
            } else if model.entries.isEmpty {
                FeedStateView(message: "暂无观看记录", retry: nil)
            } else {
                VStack(alignment: .leading, spacing: 14) {
                    HStack(spacing: 12) {
                        statCard(title: "观看视频", value: "\(model.totalCount) 个", icon: "play.rectangle.fill")
                        statCard(title: "累计时长", value: Self.durationText(model.totalSeconds), icon: "clock.fill")
                    }
                    if let longest = model.longest, let title = longest.title, !title.isEmpty {
                        VStack(alignment: .leading, spacing: 6) {
                            Text("最长观看").font(.caption).foregroundStyle(.secondary)
                            Text(title).font(.subheadline.weight(.semibold)).lineLimit(2)
                            Text(Self.durationText(longest.duration?.value ?? 0)).font(.caption).foregroundStyle(BiliPalette.rose)
                        }
                        .padding(14)
                        .frame(maxWidth: .infinity, alignment: .leading)
                        .glassSurface(radius: 14)
                    }
                    if !model.topAuthors.isEmpty {
                        VStack(alignment: .leading, spacing: 10) {
                            Text("最常观看的 UP 主").font(.headline)
                            let maxCount = max(1, model.topAuthors.first?.count ?? 1)
                            ForEach(model.topAuthors) { author in
                                VStack(alignment: .leading, spacing: 4) {
                                    HStack {
                                        Text(author.name).font(.subheadline).lineLimit(1)
                                        Spacer()
                                        Text("\(author.count) 次").font(.caption).foregroundStyle(.secondary)
                                    }
                                    ProgressView(value: Double(author.count) / Double(maxCount)).tint(BiliPalette.rose)
                                }
                            }
                        }
                        .padding(14)
                        .frame(maxWidth: .infinity, alignment: .leading)
                        .glassSurface(radius: 14)
                    }
                    Button { showShare = true } label: {
                        Label("分享观看回顾", systemImage: "square.and.arrow.up").frame(maxWidth: .infinity)
                    }
                    .buttonStyle(.borderedProminent).tint(BiliPalette.rose)
                }
                .padding(14)
            }
        }
        .navigationTitle("观看回顾")
        .navigationBarTitleDisplayMode(.inline)
        .task { await model.load() }
        .sheet(isPresented: $showShare) { ShareSheet(items: [model.summaryText]) }
    }

    private func statCard(title: String, value: String, icon: String) -> some View {
        VStack(alignment: .leading, spacing: 6) {
            Image(systemName: icon).foregroundStyle(BiliPalette.rose)
            Text(value).font(.title3.weight(.bold))
            Text(title).font(.caption).foregroundStyle(.secondary)
        }
        .padding(14)
        .frame(maxWidth: .infinity, alignment: .leading)
        .glassSurface(radius: 14)
    }

    private static func durationText(_ seconds: Int) -> String { PersonalRecapModel.durationText(seconds) }
}
