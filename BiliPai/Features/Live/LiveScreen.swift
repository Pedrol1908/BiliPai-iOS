import SwiftUI
import AVKit

struct LiveArea: Identifiable {
    let id: Int
    let name: String
}

@MainActor
final class LiveModel: ObservableObject {
    @Published var area: LiveArea = LiveArea(id: 0, name: "全部")
    @Published private(set) var rooms: [LiveRoom] = []
    @Published private(set) var loading = false
    @Published private(set) var errorMessage: String?
    private let api: BiliAPI
    let areas: [LiveArea] = [
        LiveArea(id: 0, name: "全部"), LiveArea(id: 1, name: "娱乐"),
        LiveArea(id: 2, name: "网游"), LiveArea(id: 3, name: "手游"),
        LiveArea(id: 4, name: "单机"), LiveArea(id: 5, name: "虚拟主播"),
        LiveArea(id: 6, name: "电台"), LiveArea(id: 11, name: "电视剧"),
    ]

    init(api: BiliAPI) { self.api = api }

    func load() async {
        loading = true
        errorMessage = nil
        do { rooms = try await api.liveRooms(parentArea: area.id) }
        catch { errorMessage = error.localizedDescription }
        loading = false
    }

    func selectArea(_ area: LiveArea) async {
        self.area = area
        await load()
    }
}

struct LiveScreen: View {
    let api: BiliAPI
    @StateObject private var model: LiveModel
    @State private var selectedRoom: LiveRoom?

    init(api: BiliAPI) {
        self.api = api
        _model = StateObject(wrappedValue: LiveModel(api: api))
    }

    var body: some View {
        NavigationStack {
            ScrollView {
                LazyVStack(spacing: 14) {
                    ScrollView(.horizontal, showsIndicators: false) {
                        HStack(spacing: 8) {
                            ForEach(model.areas) { area in
                                Button {
                                    _ = Task { await model.selectArea(area) }
                                } label: {
                                    Text(area.name).font(.caption.weight(.semibold))
                                        .foregroundStyle(model.area.id == area.id ? .white : .primary)
                                        .padding(.horizontal, 14).padding(.vertical, 7)
                                        .background {
                                            if model.area.id == area.id { Capsule().fill(BiliPalette.rose) }
                                            else { Capsule().fill(.ultraThinMaterial) }
                                        }
                                }
                                .buttonStyle(.plain)
                            }
                        }
                    }
                    if let error = model.errorMessage {
                        FeedStateView(message: error) { Task { await model.load() } }
                    } else {
                        LazyVGrid(columns: [GridItem(.adaptive(minimum: 165), spacing: 12)], spacing: 16) {
                            ForEach(model.rooms) { room in
                                Button { selectedRoom = room } label: { liveCard(room) }
                                .buttonStyle(.plain)
                            }
                        }
                    }
                }
                .padding(14)
            }
            .navigationTitle("直播")
            .refreshable { await model.load() }
            .task { if model.rooms.isEmpty { await model.load() } }
            .sheet(item: $selectedRoom) { room in
                LiveRoomScreen(room: room, api: api)
            }
        }
    }

    private func liveCard(_ room: LiveRoom) -> some View {
        VStack(alignment: .leading, spacing: 7) {
            ZStack(alignment: .topLeading) {
                PosterImage(url: room.userCover ?? room.cover, ratio: 16 / 9, cornerRadius: 12)
                PillTag(text: "LIVE", tint: BiliPalette.rose).padding(7)
            }
            Text(room.title ?? "").font(.subheadline.weight(.medium)).lineLimit(2)
            HStack {
                Text(room.uname ?? "主播").font(.caption).foregroundStyle(.secondary).lineLimit(1)
                Spacer()
                MetricText(symbol: "eye", value: compactCount(room.online?.value ?? 0))
            }
        }
    }
}

struct LiveRoomScreen: View {
    let room: LiveRoom
    let api: BiliAPI
    @State private var player: AVPlayer?
    @State private var detail: LiveRoomDetail?
    @State private var danmaku: [String] = []
    @State private var errorMessage: String?
    @StateObject private var socket = LiveDanmakuSocket()
    @Environment(\.dismiss) private var dismiss

    var body: some View {
        ZStack {
            Color.black.ignoresSafeArea()
            VStack(spacing: 0) {
                ZStack {
                    if let player {
                        VideoPlayer(player: player)
                            .aspectRatio(16 / 9, contentMode: .fit)
                    } else {
                        Rectangle().fill(Color.black).aspectRatio(16 / 9, contentMode: .fit)
                        ProgressView().tint(.white)
                    }
                    VStack {
                        Spacer()
                        ForEach(danmaku.suffix(5), id: \.self) { text in
                            Text(text).font(.caption).foregroundStyle(.white)
                                .padding(.horizontal, 8).padding(.vertical, 3)
                                .background(.black.opacity(0.45), in: Capsule())
                                .frame(maxWidth: .infinity, alignment: .leading)
                        }
                    }
                    .padding(12)
                    .allowsHitTesting(false)
                }
                if let detail = detail?.room_info {
                    VStack(alignment: .leading, spacing: 6) {
                        Text(detail.title ?? room.title ?? "").font(.headline)
                        Text("\(detail.areaName ?? "直播") · \(compactCount(detail.online?.value ?? 0)) 人气")
                            .font(.caption).foregroundStyle(.secondary)
                        Text(errorMessage ?? "").font(.caption).foregroundStyle(.orange)
                        Spacer()
                    }
                    .padding(14)
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .background(.regularMaterial)
                }
            }
        }
        .toolbar {
            ToolbarItem(placement: .topBarLeading) { Button("关闭") { dismiss() } }
        }
        .task { await load() }
        .onDisappear {
            socket.disconnect()
            player?.pause()
            player = nil
        }
    }

    private func load() async {
        let roomID = room.roomid?.value ?? 0
        do {
            detail = try await api.liveRoomDetail(roomID: roomID)
            guard let urlString = try await api.livePlayURL(roomID: roomID), let url = URL(string: urlString) else {
                errorMessage = "当前直播间暂无可用 HLS 流"
                return
            }
            try? AVAudioSession.sharedInstance().setCategory(.playback, mode: .moviePlayback)
            try? AVAudioSession.sharedInstance().setActive(true)
            let p = AVPlayer(url: url)
            p.play()
            player = p
            socket.onMessage = { (text: String) in
                guard !DanmakuFilterStore.shared.blocks(text),
                      !JSPluginRuntime.shared.shouldHideLiveDanmaku(text) else { return }
                Task { @MainActor in
                    self.danmaku.append(text)
                    if self.danmaku.count > 40 { self.danmaku.removeFirst(self.danmaku.count - 40) }
                }
            }
            socket.connect(roomID: roomID)
        } catch {
            errorMessage = error.localizedDescription
        }
    }
}