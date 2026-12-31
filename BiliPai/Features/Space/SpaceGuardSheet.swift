import SwiftUI

@MainActor
final class SpaceGuardModel: ObservableObject {
    @Published private(set) var tops: [SpaceGuardMemberItem] = []
    @Published private(set) var items: [SpaceGuardMemberItem] = []
    @Published private(set) var loading = false
    @Published private(set) var loadingMore = false
    @Published private(set) var errorMessage: String?
    @Published private(set) var hasMore = true
    private let api: BiliAPI
    private let ruid: Int
    private var page = 1

    init(api: BiliAPI, ruid: Int) { self.api = api; self.ruid = ruid }

    func load(reset: Bool = true) async {
        if reset {
            guard !loading else { return }
            loading = true
            errorMessage = nil
            page = 1
            hasMore = true
        } else {
            guard !loadingMore, hasMore else { return }
            loadingMore = true
        }
        do {
            let result = try await api.spaceMemberGuard(ruid: ruid, page: page)
            if reset {
                tops = Array(result.list.prefix(3))
                items = Array(result.list.dropFirst(3))
            } else {
                let existing = Set(items.map { $0.id })
                items.append(contentsOf: result.list.filter { !existing.contains($0.id) })
            }
            hasMore = result.hasMore
            page += 1
        } catch {
            errorMessage = error.localizedDescription
        }
        loading = false
        loadingMore = false
    }
}

/// 空间大航海 / 舰队弹窗（对齐上游 SpaceMemberGuardViewModel：前 3 名展示 + 其余分页）
struct SpaceGuardSheet: View {
    let ruid: Int
    let upName: String
    let api: BiliAPI
    @StateObject private var model: SpaceGuardModel
    @Environment(\.dismiss) private var dismiss

    init(ruid: Int, upName: String, api: BiliAPI) {
        self.ruid = ruid
        self.upName = upName
        self.api = api
        _model = StateObject(wrappedValue: SpaceGuardModel(api: api, ruid: ruid))
    }

    var body: some View {
        NavigationStack {
            ScrollView {
                LazyVStack(spacing: 12) {
                    Text("\(upName) 的舰队").font(.headline).frame(maxWidth: .infinity, alignment: .leading)
                    if model.loading && model.tops.isEmpty && model.items.isEmpty {
                        ProgressView().tint(BiliPalette.rose).padding(.top, 60)
                    } else if let error = model.errorMessage, model.tops.isEmpty, model.items.isEmpty {
                        FeedStateView(message: error) { Task { await model.load() } }
                    } else if model.tops.isEmpty && model.items.isEmpty {
                        Text("暂无舰队成员").font(.footnote).foregroundStyle(.secondary).padding(.top, 40)
                    } else {
                        if !model.tops.isEmpty { topSection }
                        if !model.items.isEmpty { listSection }
                        if model.loadingMore { ProgressView().tint(BiliPalette.rose).padding(.vertical, 8) }
                        else if let error = model.errorMessage {
                            Text(error).font(.caption2).foregroundStyle(.secondary)
                        }
                    }
                }
                .padding(14)
            }
            .navigationTitle("大航海")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar { ToolbarItem(placement: .topBarTrailing) { Button("完成") { dismiss() } } }
            .task { await model.load() }
        }
    }

    private var topSection: some View {
        HStack(alignment: .top, spacing: 10) {
            ForEach(Array(model.tops.enumerated()), id: \.element.id) { index, item in
                VStack(spacing: 6) {
                    Image(systemName: index == 0 ? "crown.fill" : "crown")
                        .font(.title3).foregroundStyle(index == 0 ? .yellow : BiliPalette.rose)
                    PosterImage(url: item.face, ratio: 1, cornerRadius: 26).frame(width: 52, height: 52)
                    Text(item.displayName).font(.caption.weight(.semibold)).lineLimit(1)
                    Text(item.guardTitle).font(.caption2).foregroundStyle(BiliPalette.rose)
                }
                .padding(10)
                .frame(maxWidth: .infinity)
                .glassSurface(radius: 14)
            }
        }
    }

    private var listSection: some View {
        VStack(spacing: 8) {
            ForEach(Array(model.items.enumerated()), id: \.element.id) { index, item in
                HStack(spacing: 10) {
                    Text("\(index + 4)").font(.caption.weight(.bold)).monospacedDigit()
                        .foregroundStyle(.secondary).frame(width: 24, alignment: .leading)
                    PosterImage(url: item.face, ratio: 1, cornerRadius: 18).frame(width: 38, height: 38)
                    VStack(alignment: .leading, spacing: 2) {
                        Text(item.displayName).font(.subheadline.weight(.semibold)).lineLimit(1)
                        Text(item.guardTitle).font(.caption2).foregroundStyle(BiliPalette.rose)
                    }
                    Spacer(minLength: 0)
                }
                .padding(10)
                .frame(maxWidth: .infinity, alignment: .leading)
                .glassSurface(radius: 12)
                .onAppear {
                    if item.id == model.items.last?.id {
                        Task { await model.load(reset: false) }
                    }
                }
            }
        }
    }
}
