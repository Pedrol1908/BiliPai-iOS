import SwiftUI

@MainActor
final class LiveVoteModel: ObservableObject {
    @Published private(set) var snapshot: LiveVoteSnapshot?
    @Published private(set) var loading = false
    @Published private(set) var errorMessage: String?
    private let api: BiliAPI
    private let roomID: Int

    init(api: BiliAPI, roomID: Int) {
        self.api = api
        self.roomID = roomID
    }

    func load() async {
        guard !loading else { return }
        guard roomID > 0 else { errorMessage = "缺少直播间信息"; return }
        loading = true
        errorMessage = nil
        do {
            snapshot = try await api.liveVoteSnapshot(roomID: roomID)
        } catch {
            errorMessage = error.localizedDescription
        }
        loading = false
    }
}

/// 直播间互动投票（适配上游 LiveVoteSnapshot / parseLiveVotePanel / parseLiveVoteHistory）
struct LiveVoteSheet: View {
    let roomID: Int
    let api: BiliAPI
    @StateObject private var model: LiveVoteModel
    @Environment(\.dismiss) private var dismiss

    init(roomID: Int, api: BiliAPI) {
        self.roomID = roomID
        self.api = api
        _model = StateObject(wrappedValue: LiveVoteModel(api: api, roomID: roomID))
    }

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 14) {
                    if model.loading && model.snapshot == nil {
                        ProgressView().tint(BiliPalette.rose).padding(.top, 60).frame(maxWidth: .infinity)
                    } else if let error = model.errorMessage, model.snapshot == nil {
                        FeedStateView(message: error) { Task { await model.load() } }
                    } else if let snapshot = model.snapshot {
                        if let current = snapshot.current {
                            voteCard(current, active: true)
                        } else {
                            Text("当前暂无进行中的投票")
                                .font(.footnote).foregroundStyle(.secondary)
                                .frame(maxWidth: .infinity, alignment: .center).padding(.vertical, 24)
                        }
                        if !snapshot.history.isEmpty {
                            Text("历史投票").font(.subheadline.weight(.bold))
                            ForEach(snapshot.history) { item in
                                voteCard(item, active: false)
                            }
                        }
                    }
                }
                .padding(16)
            }
            .navigationTitle("直播间投票")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar { ToolbarItem(placement: .topBarTrailing) { Button("完成") { dismiss() } } }
            .task { if model.snapshot == nil && !model.loading { await model.load() } }
        }
    }

    private func voteCard(_ info: LiveVoteInfo, active: Bool) -> some View {
        VStack(alignment: .leading, spacing: 8) {
            HStack(spacing: 8) {
                Text(info.question).font(.subheadline.weight(.semibold))
                Spacer()
                PillTag(text: active ? "进行中" : "已结束", tint: active ? BiliPalette.rose : .secondary)
            }
            ForEach(info.options) { option in
                optionRow(option)
            }
            if active && info.remainingMillis > 0 {
                Text("剩余 \(info.remainingText)").font(.caption2).foregroundStyle(.secondary)
            }
            if !info.endTimeText.isEmpty {
                Text("结束时间：\(info.endTimeText)").font(.caption2).foregroundStyle(.secondary)
            }
            if !info.resultText.isEmpty {
                Text(info.resultText).font(.caption).foregroundStyle(BiliPalette.sky)
            }
        }
        .padding(12)
        .glassSurface(radius: 14)
    }

    private func optionRow(_ option: LiveVoteOption) -> some View {
        VStack(alignment: .leading, spacing: 4) {
            HStack {
                Text(option.description).font(.caption)
                Spacer()
                Text(String(format: "%.0f%%", option.percent * 100))
                    .font(.caption2.weight(.semibold).monospacedDigit())
                    .foregroundStyle(BiliPalette.rose)
            }
            ProgressView(value: option.percent).tint(BiliPalette.rose)
        }
    }
}
