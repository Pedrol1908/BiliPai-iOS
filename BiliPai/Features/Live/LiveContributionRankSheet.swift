import SwiftUI

struct LiveRankTypeOption: Identifiable {
    var id: String { apiValue }
    let title: String
    let switchValue: String
    let apiValue: String
}

@MainActor
final class LiveContributionRankModel: ObservableObject {
    static let types: [LiveRankTypeOption] = [
        LiveRankTypeOption(title: "在线榜", switchValue: "contribution_rank", apiValue: "online_rank"),
        LiveRankTypeOption(title: "日榜", switchValue: "today_rank", apiValue: "daily_rank"),
        LiveRankTypeOption(title: "周榜", switchValue: "current_week_rank", apiValue: "weekly_rank"),
        LiveRankTypeOption(title: "月榜", switchValue: "current_month_rank", apiValue: "monthly_rank"),
    ]

    @Published var typeIndex = 0
    @Published private(set) var items: [LiveContributionRankItem] = []
    @Published private(set) var loading = false
    @Published private(set) var errorMessage: String?
    private let api: BiliAPI
    private let roomID: Int
    private let ruid: Int

    init(api: BiliAPI, roomID: Int, ruid: Int) {
        self.api = api
        self.roomID = roomID
        self.ruid = ruid
    }

    func load() async {
        guard !loading else { return }
        guard roomID > 0, ruid > 0 else {
            errorMessage = "缺少直播间或主播信息"
            return
        }
        loading = true
        errorMessage = nil
        let option = Self.types[min(max(typeIndex, 0), Self.types.count - 1)]
        do {
            items = try await api.liveContributionRank(roomID: roomID, ruid: ruid, type: option.apiValue, switchValue: option.switchValue)
        } catch {
            errorMessage = error.localizedDescription
        }
        loading = false
    }

    func selectType(_ index: Int) async {
        guard index != typeIndex else { return }
        typeIndex = index
        items = []
        await load()
    }
}

/// 直播间高能榜（适配上游 LiveContributionRankSheet / LiveContributionRankType）
struct LiveContributionRankSheet: View {
    let roomID: Int
    let ruid: Int
    let api: BiliAPI
    @StateObject private var model: LiveContributionRankModel
    @Environment(\.dismiss) private var dismiss

    init(roomID: Int, ruid: Int, api: BiliAPI) {
        self.roomID = roomID
        self.ruid = ruid
        self.api = api
        _model = StateObject(wrappedValue: LiveContributionRankModel(api: api, roomID: roomID, ruid: ruid))
    }

    var body: some View {
        NavigationStack {
            VStack(spacing: 0) {
                Picker("榜单类型", selection: $model.typeIndex) {
                    ForEach(Array(LiveContributionRankModel.types.enumerated()), id: \.offset) { idx, option in
                        Text(option.title).tag(idx)
                    }
                }
                .pickerStyle(.segmented)
                .padding(.horizontal, 16)
                .padding(.vertical, 10)
                .onChange(of: model.typeIndex) { _, _ in
                    Task { await model.load() }
                }
                ScrollView {
                    LazyVStack(spacing: 8) {
                        if model.loading && model.items.isEmpty {
                            ProgressView().tint(BiliPalette.rose).padding(.top, 60)
                        } else if let error = model.errorMessage, model.items.isEmpty {
                            FeedStateView(message: error) { Task { await model.load() } }
                        } else if model.items.isEmpty {
                            FeedStateView(message: "暂无高能榜数据", retry: nil)
                        } else {
                            ForEach(model.items) { item in
                                row(item)
                            }
                        }
                    }
                    .padding(16)
                }
            }
            .navigationTitle("高能榜")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar { ToolbarItem(placement: .topBarTrailing) { Button("完成") { dismiss() } } }
            .task { if model.items.isEmpty && !model.loading { await model.load() } }
        }
    }

    private func row(_ item: LiveContributionRankItem) -> some View {
        HStack(spacing: 10) {
            Text((item.rank?.value).map { "\($0)" } ?? "-")
                .font(.caption.weight(.bold).monospacedDigit())
                .foregroundStyle((item.rank?.value ?? 0) <= 3 ? BiliPalette.rose : .secondary)
                .frame(width: 28, alignment: .trailing)
            AsyncImage(url: URL(string: item.face ?? "")) { phase in
                if case .success(let img) = phase { img.resizable().scaledToFill() }
                else { Circle().fill(BiliPalette.brandGradient) }
            }
            .frame(width: 38, height: 38)
            .clipShape(Circle())
            VStack(alignment: .leading, spacing: 2) {
                Text(item.name ?? "用户 \(item.uid?.value ?? 0)")
                    .font(.subheadline.weight(.semibold))
                    .lineLimit(1)
                if let medal = item.medalInfo, let name = medal.medalName, !name.isEmpty {
                    Text("\(name) Lv.\(medal.level?.value ?? 0)")
                        .font(.caption2)
                        .foregroundStyle(.secondary)
                }
            }
            Spacer()
            Text((item.score?.value ?? 0) > 0 ? "\(item.score?.value ?? 0)" : "-")
                .font(.caption.weight(.semibold).monospacedDigit())
                .foregroundStyle(BiliPalette.rose)
        }
        .padding(10)
        .glassSurface(radius: 12)
    }
}
