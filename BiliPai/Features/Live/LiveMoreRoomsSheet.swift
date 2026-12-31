import SwiftUI

@MainActor
final class LiveMoreRoomsModel: ObservableObject {
    @Published private(set) var rooms: [LiveRoom] = []
    @Published private(set) var loading = false
    @Published private(set) var errorMessage: String?
    private let api: BiliAPI

    init(api: BiliAPI) { self.api = api }

    func load() async {
        guard !loading else { return }
        loading = true
        errorMessage = nil
        do { rooms = try await api.liveRooms(page: 1, sortType: "online") }
        catch { errorMessage = error.localizedDescription }
        loading = false
    }
}

/// 更多直播间弹窗（直播中切换房间）
struct LiveMoreRoomsSheet: View {
    let api: BiliAPI
    let onSelect: (LiveRoom) -> Void
    @StateObject private var model: LiveMoreRoomsModel
    @Environment(\.dismiss) private var dismiss

    init(api: BiliAPI, onSelect: @escaping (LiveRoom) -> Void) {
        self.api = api
        self.onSelect = onSelect
        _model = StateObject(wrappedValue: LiveMoreRoomsModel(api: api))
    }

    var body: some View {
        NavigationStack {
            Group {
                if model.loading && model.rooms.isEmpty {
                    ProgressView().tint(BiliPalette.rose).frame(maxWidth: .infinity, maxHeight: .infinity)
                } else if let error = model.errorMessage, model.rooms.isEmpty {
                    FeedStateView(message: error) { Task { await model.load() } }
                } else if model.rooms.isEmpty {
                    Text("暂无可切换的直播间").font(.footnote).foregroundStyle(.secondary)
                } else {
                    List(model.rooms) { room in
                        Button {
                            onSelect(room)
                            dismiss()
                        } label: {
                            HStack(spacing: 10) {
                                PosterImage(url: room.userCover ?? room.cover, ratio: 16.0 / 9.0, cornerRadius: 8).frame(width: 96)
                                VStack(alignment: .leading, spacing: 3) {
                                    Text(room.title ?? "直播间").font(.subheadline.weight(.semibold)).lineLimit(2)
                                    Text(room.uname ?? "主播").font(.caption2).foregroundStyle(.secondary)
                                    Text("\(room.areaName ?? "直播") · \(compactCount(room.online?.value ?? 0))").font(.caption2).foregroundStyle(.secondary)
                                }
                            }
                        }
                        .buttonStyle(.plain)
                    }
                    .listStyle(.plain)
                }
            }
            .navigationTitle("更多直播间")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar { ToolbarItem(placement: .topBarTrailing) { Button("完成") { dismiss() } } }
            .task { if model.rooms.isEmpty && !model.loading { await model.load() } }
        }
    }
}
