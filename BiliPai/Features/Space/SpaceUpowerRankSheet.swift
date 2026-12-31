import SwiftUI

@MainActor
final class SpaceUpowerRankModel: ObservableObject {
    @Published private(set) var items: [SpaceUpowerRankItem] = []
    @Published private(set) var tabs: [SpaceUpowerLevelInfo] = []
    @Published private(set) var selectedType: Int?
    @Published private(set) var totalCount = 0
    @Published private(set) var loading = false
    @Published private(set) var errorMessage: String?
    private let api: BiliAPI
    private let upMid: Int

    init(api: BiliAPI, upMid: Int) { self.api = api; self.upMid = upMid }

    func load(privilegeType: Int? = nil) async {
        loading = true
        errorMessage = nil
        do {
            let data = try await api.spaceUpowerRank(upMid: upMid, privilegeType: privilegeType)
            selectedType = privilegeType
            items = data.items
            if tabs.isEmpty || privilegeType == nil {
                tabs = data.levels
                let sum = data.levels.reduce(0) { $0 + ($1.memberTotal?.value ?? 0) }
                totalCount = sum > 0 ? sum : data.items.count
            }
        } catch {
            errorMessage = error.localizedDescription
        }
        loading = false
    }
}

/// 空间充电排行弹窗（对齐上游 SpaceUpowerRankViewModel / 充电排行）
struct SpaceUpowerRankSheet: View {
    let upMid: Int
    let upName: String
    let api: BiliAPI
    @StateObject private var model: SpaceUpowerRankModel
    @Environment(\.dismiss) private var dismiss

    init(upMid: Int, upName: String, api: BiliAPI) {
        self.upMid = upMid
        self.upName = upName
        self.api = api
        _model = StateObject(wrappedValue: SpaceUpowerRankModel(api: api, upMid: upMid))
    }

    var body: some View {
        NavigationStack {
            ScrollView {
                LazyVStack(spacing: 10) {
                    header
                    if model.tabs.count > 1 { tabRow }
                    if model.loading && model.items.isEmpty {
                        ProgressView().tint(BiliPalette.rose).padding(.top, 60)
                    } else if let error = model.errorMessage, model.items.isEmpty {
                        FeedStateView(message: error) { Task { await model.load(privilegeType: model.selectedType) } }
                    } else if model.items.isEmpty {
                        Text("暂无充电用户").font(.footnote).foregroundStyle(.secondary).padding(.top, 40)
                    } else {
                        ForEach(Array(model.items.enumerated()), id: \.element.id) { index, item in
                            rankRow(index: index, item: item)
                        }
                        if model.loading { ProgressView().tint(BiliPalette.rose).padding(.vertical, 8) }
                    }
                }
                .padding(14)
            }
            .navigationTitle("充电排行")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar { ToolbarItem(placement: .topBarTrailing) { Button("完成") { dismiss() } } }
            .task { await model.load() }
        }
    }

    private var header: some View {
        VStack(alignment: .leading, spacing: 4) {
            Text(upName).font(.headline)
            Text("\(model.totalCount) 人为 TA 充电").font(.caption).foregroundStyle(.secondary)
        }
        .padding(12)
        .frame(maxWidth: .infinity, alignment: .leading)
        .glassSurface(radius: 14)
    }

    private var tabRow: some View {
        ScrollView(.horizontal, showsIndicators: false) {
            HStack(spacing: 8) {
                tabChip(title: "全部", selected: model.selectedType == nil) {
                    Task { await model.load(privilegeType: nil) }
                }
                ForEach(model.tabs) { tab in
                    tabChip(title: tab.displayName, selected: model.selectedType == tab.privilegeType?.value) {
                        Task { await model.load(privilegeType: tab.privilegeType?.value) }
                    }
                }
            }
        }
    }

    private func tabChip(title: String, selected: Bool, action: @escaping () -> Void) -> some View {
        Button(action: action) {
            Text(title).font(.caption.weight(.semibold))
                .foregroundStyle(selected ? .white : .primary)
                .padding(.horizontal, 12).padding(.vertical, 6)
                .background {
                    if selected { Capsule().fill(BiliPalette.rose) }
                    else { Capsule().fill(.ultraThinMaterial) }
                }
        }
        .buttonStyle(.plain)
    }

    private func rankRow(index: Int, item: SpaceUpowerRankItem) -> some View {
        HStack(spacing: 10) {
            Text("\(index + 1)").font(.caption.weight(.bold)).monospacedDigit()
                .foregroundStyle(index < 3 ? BiliPalette.rose : .secondary)
                .frame(width: 24, alignment: .leading)
            PosterImage(url: item.avatar, ratio: 1, cornerRadius: 18).frame(width: 40, height: 40)
            VStack(alignment: .leading, spacing: 2) {
                Text(item.displayName).font(.subheadline.weight(.semibold)).lineLimit(1)
                if let day = item.day?.value, day > 0 {
                    Text("已充电 \(day) 天").font(.caption2).foregroundStyle(.secondary)
                }
            }
            Spacer(minLength: 0)
        }
        .padding(10)
        .frame(maxWidth: .infinity, alignment: .leading)
        .glassSurface(radius: 12)
    }
}
