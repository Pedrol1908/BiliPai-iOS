import SwiftUI
import AVKit
import UIKit

struct LiveArea: Identifiable {
    let id: Int
    let name: String
}

@MainActor
final class LiveModel: ObservableObject {
    @Published var area: LiveArea = LiveArea(id: 0, name: "全部")
    @Published private(set) var parents: [LiveAreaParent] = []
    @Published private(set) var rooms: [LiveRoom] = []
    @Published private(set) var loading = false
    @Published private(set) var loadingMore = false
    @Published private(set) var errorMessage: String?
    @Published private(set) var selectedChild: LiveAreaChild?
    @Published private(set) var followingMode = false
    @Published var sortType = "online"
    private var page = 1
    private var hasMore = true
    private let api: BiliAPI
    private let vault: CredentialVault
    private let fallbackAreas: [LiveArea] = [
        LiveArea(id: 0, name: "全部"), LiveArea(id: 1, name: "娱乐"),
        LiveArea(id: 2, name: "网游"), LiveArea(id: 3, name: "手游"),
        LiveArea(id: 4, name: "单机"), LiveArea(id: 5, name: "虚拟主播"),
        LiveArea(id: 6, name: "电台"), LiveArea(id: 11, name: "电视剧"),
    ]

    init(api: BiliAPI, vault: CredentialVault) {
        self.api = api
        self.vault = vault
    }

    /// 父分区：优先使用上游 room/v1/Area/getList 返回的真实分区，接口失败时回退内置列表
    var areas: [LiveArea] {
        guard !parents.isEmpty else { return fallbackAreas }
        var list: [LiveArea] = [LiveArea(id: 0, name: "全部")]
        for parent in parents { list.append(LiveArea(id: parent.id, name: parent.name ?? "分区")) }
        return list
    }

    var subAreas: [LiveAreaChild] {
        guard area.id != 0 else { return [] }
        return parents.first(where: { $0.id == area.id })?.list ?? []
    }

    func load() async {
        loading = true
        errorMessage = nil
        if parents.isEmpty {
            parents = (try? await api.liveAreaList()) ?? []
        }
        await loadRooms(reset: true)
        loading = false
    }

    private func loadRooms(reset: Bool) async {
        if reset {
            page = 1
            hasMore = true
            loading = true
        } else {
            guard hasMore, !loadingMore else { return }
            loadingMore = true
        }
        errorMessage = nil
        do {
            let incoming: [LiveRoom]
            if followingMode {
                incoming = try await api.followedLive(page: page, pageSize: 20)
            } else {
                incoming = try await api.liveRooms(parentArea: area.id, areaID: selectedChild?.numericID ?? 0, page: page, sortType: sortType)
            }
            if reset {
                rooms = incoming
            } else {
                let existing = Set(rooms.map { $0.id })
                rooms.append(contentsOf: incoming.filter { !existing.contains($0.id) })
            }
            hasMore = incoming.count >= 20
            if hasMore { page += 1 }
        } catch {
            errorMessage = error.localizedDescription
        }
        if reset { loading = false } else { loadingMore = false }
    }

    func loadMoreIfNeeded(current room: LiveRoom) async {
        guard room.id == rooms.last?.id, hasMore, !loading, !loadingMore else { return }
        await loadRooms(reset: false)
    }

    func selectArea(_ area: LiveArea) async {
        guard area.id != self.area.id || followingMode else { return }
        self.area = area
        selectedChild = nil
        followingMode = false
        await loadRooms(reset: true)
    }

    /// 切换「关注的直播」（上游 getFollowedLive，需要登录）
    func setFollowing(_ enabled: Bool) async {
        guard enabled != followingMode else { return }
        if enabled && !vault.isLoggedIn {
            errorMessage = "请先登录后查看关注的直播"
            return
        }
        followingMode = enabled
        await loadRooms(reset: true)
    }

    func selectChild(_ child: LiveAreaChild?) async {
        guard child?.id != selectedChild?.id else { return }
        selectedChild = child
        await loadRooms(reset: true)
    }

    func selectSort(_ type: String) async {
        guard type != sortType else { return }
        sortType = type
        await loadRooms(reset: true)
    }
}

struct LiveScreen: View {
    let api: BiliAPI
    @StateObject private var model: LiveModel
    @State private var selectedRoom: LiveRoom?

    let vault: CredentialVault

    init(api: BiliAPI, vault: CredentialVault) {
        self.api = api
        self.vault = vault
        _model = StateObject(wrappedValue: LiveModel(api: api, vault: vault))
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
                    if !model.subAreas.isEmpty && !model.followingMode { subAreaBar }
                    sortBar
                    if let error = model.errorMessage, model.rooms.isEmpty {
                        FeedStateView(message: error) { Task { await model.load() } }
                    } else {
                        LazyVGrid(columns: [GridItem(.adaptive(minimum: 165), spacing: 12)], spacing: 16) {
                            ForEach(model.rooms) { room in
                                Button { selectedRoom = room } label: { liveCard(room) }
                                .buttonStyle(.plain)
                                .task { await model.loadMoreIfNeeded(current: room) }
                            }
                        }
                        if model.loadingMore {
                            ProgressView().tint(BiliPalette.rose).padding(.vertical, 8)
                        } else if let error = model.errorMessage {
                            Text(error).font(.caption2).foregroundStyle(.secondary)
                        }
                    }
                }
                .padding(14)
            }
            .navigationTitle("直播")
            .refreshable { await model.load() }
            .task { if model.rooms.isEmpty { await model.load() } }
            .sheet(item: $selectedRoom) { room in
                LiveRoomScreen(room: room, api: api, vault: vault)
            }
        }
    }

    private var subAreaBar: some View {
        ScrollView(.horizontal, showsIndicators: false) {
            HStack(spacing: 8) {
                Button {
                    Task { await model.selectChild(nil) }
                } label: {
                    chip("全部", selected: model.selectedChild == nil)
                }
                .buttonStyle(.plain)
                ForEach(model.subAreas) { child in
                    Button {
                        Task { await model.selectChild(child) }
                    } label: {
                        chip(child.name ?? "分区", selected: model.selectedChild?.id == child.id)
                    }
                    .buttonStyle(.plain)
                }
            }
        }
    }

    private var sortBar: some View {
        HStack(spacing: 8) {
            Button {
                Task { await model.setFollowing(!model.followingMode) }
            } label: {
                chip(model.followingMode ? "关注中" : "关注", selected: model.followingMode)
            }
            .buttonStyle(.plain)
            if !model.followingMode {
                ForEach([("online", "人气"), ("live_time", "最新开播")], id: \.0) { item in
                    Button {
                        Task { await model.selectSort(item.0) }
                    } label: {
                        chip(item.1, selected: model.sortType == item.0)
                    }
                    .buttonStyle(.plain)
                }
            }
            Spacer()
        }
    }

    private func chip(_ title: String, selected: Bool) -> some View {
        Text(title)
            .font(.caption2.weight(.semibold))
            .foregroundStyle(selected ? .white : .primary)
            .padding(.horizontal, 12)
            .padding(.vertical, 6)
            .background {
                if selected { Capsule().fill(BiliPalette.sky) }
                else { Capsule().fill(.ultraThinMaterial) }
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
    @State private var room: LiveRoom
    let api: BiliAPI
    let vault: CredentialVault
    @State private var player: AVPlayer?
    @State private var detail: LiveRoomDetail?
    @State private var danmaku: [String] = []
    @State private var errorMessage: String?
    @State private var likeMessage: String?
    @State private var liked = false
    @State private var showRank = false
    @State private var showVote = false
    @State private var showEmoticons = false
    @State private var redPocket: LiveRedPocketInfo?
    @State private var danmakuText = ""
    @State private var sendingDanmaku = false
    @State private var followingAnchor = false
    @State private var showLiveShare = false
    @State private var showLiveMessageShare = false
    @State private var showShareDynamic = false
    @State private var superChats: [LiveSuperChatMessage] = []
    @State private var liveQuality = 80
    @State private var showDanmakuSettings = false
    @ObservedObject private var danmakuDisplay = LiveDanmakuDisplaySettings.shared
    @StateObject private var socket = LiveDanmakuSocket()
    @State private var showMoreRooms = false
    @Environment(\.dismiss) private var dismiss

    init(room: LiveRoom, api: BiliAPI, vault: CredentialVault) {
        self.api = api
        self.vault = vault
        _room = State(initialValue: room)
    }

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
                    if danmakuDisplay.showDanmaku {
                        VStack {
                            Spacer()
                            ForEach(danmaku.suffix(danmakuDisplay.maxLines), id: \.self) { text in
                                Text(text)
                                    .font(.system(size: 12 * danmakuDisplay.fontScale))
                                    .foregroundStyle(.white)
                                    .padding(.horizontal, 8).padding(.vertical, 3)
                                    .background(.black.opacity(0.45), in: Capsule())
                                    .opacity(danmakuDisplay.opacity)
                                    .frame(maxWidth: .infinity, alignment: .leading)
                            }
                        }
                        .padding(12)
                        .allowsHitTesting(false)
                    }
                    if let sc = superChats.last {
                        VStack(alignment: .leading, spacing: 2) {
                            Text("醒目留言 ¥\(sc.price) · \(sc.uname)")
                                .font(.caption2.weight(.bold)).foregroundStyle(.yellow)
                            Text(sc.message).font(.caption).foregroundStyle(.white).lineLimit(2)
                        }
                        .padding(8)
                        .background(.black.opacity(0.55), in: RoundedRectangle(cornerRadius: 10))
                        .padding(10)
                        .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .topLeading)
                        .allowsHitTesting(false)
                    }
                }
                if let detail = detail?.roomInfo {
                    VStack(alignment: .leading, spacing: 6) {
                        Text(detail.title ?? room.title ?? "").font(.headline)
                        Text("\(detail.areaName ?? "直播") · \(compactCount(detail.online?.value ?? 0)) 人气")
                            .font(.caption).foregroundStyle(.secondary)
                        HStack(spacing: 10) {
                            Button {
                                showRank = true
                            } label: {
                                Label("高能榜", systemImage: "trophy")
                                    .font(.caption.weight(.semibold))
                            }
                            .buttonStyle(.bordered)
                            .tint(BiliPalette.rose)
                            Button {
                                Task { await likeLive(roomID: detail.roomId?.value ?? room.roomid?.value ?? 0) }
                            } label: {
                                Label(liked ? "已点赞" : "点赞", systemImage: liked ? "hand.thumbsup.fill" : "hand.thumbsup")
                                    .font(.caption.weight(.semibold))
                            }
                            .buttonStyle(.bordered)
                            .tint(BiliPalette.rose)
                            Button {
                                showVote = true
                            } label: {
                                Label("投票", systemImage: "chart.bar.xaxis")
                                    .font(.caption.weight(.semibold))
                            }
                            .buttonStyle(.bordered)
                            .tint(BiliPalette.rose)
                            Button {
                                showEmoticons = true
                            } label: {
                                Label("表情", systemImage: "face.smiling")
                                    .font(.caption.weight(.semibold))
                            }
                            .buttonStyle(.bordered)
                            .tint(BiliPalette.rose)
                            if let anchorID = detail.uid?.value, anchorID > 0 {
                                Button {
                                    Task { await toggleAnchorFollow(anchorID) }
                                } label: {
                                    Label(followingAnchor ? "已关注" : "关注主播", systemImage: followingAnchor ? "person.badge.minus" : "person.badge.plus")
                                        .font(.caption.weight(.semibold))
                                }
                                .buttonStyle(.bordered)
                                .tint(BiliPalette.rose)
                            }
                        }
                        if let likeMessage {
                            Text(likeMessage).font(.caption2).foregroundStyle(BiliPalette.rose)
                        }
                        if let pocket = redPocket {
                            Button {
                                if !pocket.danmu.isEmpty {
                                    UIPasteboard.general.string = pocket.danmu
                                    likeMessage = "已复制红包口令「\(pocket.danmu)」"
                                }
                            } label: {
                                VStack(alignment: .leading, spacing: 3) {
                                    Text("天选红包 · \(pocket.senderName)")
                                        .font(.caption.weight(.semibold)).foregroundStyle(BiliPalette.rose)
                                    Text("口令：\(pocket.danmu) · 剩余 \(pocket.remainingSeconds) 秒")
                                        .font(.caption2).foregroundStyle(.primary)
                                    if !pocket.awardsText.isEmpty {
                                        Text(pocket.awardsText).font(.caption2).foregroundStyle(.secondary)
                                    }
                                }
                                .padding(8)
                                .frame(maxWidth: .infinity, alignment: .leading)
                                .glassSurface(radius: 10)
                            }
                            .buttonStyle(.plain)
                        }
                        Text(errorMessage ?? "").font(.caption).foregroundStyle(.orange)
                        Spacer()
                    }
                    .padding(14)
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .background(.regularMaterial)
                }
                if detail != nil {
                    HStack(spacing: 8) {
                        TextField("发条弹幕…", text: $danmakuText)
                            .textFieldStyle(.roundedBorder)
                            .onSubmit { Task { await sendDanmaku() } }
                        Button {
                            Task { await sendDanmaku() }
                        } label: {
                            if sendingDanmaku {
                                ProgressView().scaleEffect(0.8)
                            } else {
                                Label("发送", systemImage: "paperplane.fill")
                                    .font(.caption.weight(.semibold))
                            }
                        }
                        .buttonStyle(.borderedProminent)
                        .tint(BiliPalette.rose)
                        .disabled(sendingDanmaku || danmakuText.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty)
                    }
                    .padding(.horizontal, 12)
                    .padding(.vertical, 10)
                    .background(.regularMaterial)
                }
            }
        }
        .toolbar {
            ToolbarItem(placement: .topBarLeading) { Button("关闭") { dismiss() } }
            ToolbarItemGroup(placement: .topBarTrailing) {
                Button { showMoreRooms = true } label: {
                    Image(systemName: "rectangle.stack")
                }
                Menu {
                    ForEach([(10000, "原画"), (400, "蓝光"), (250, "超清"), (150, "高清"), (80, "流畅")], id: \.0) { item in
                        Button {
                            Task { await switchLiveQuality(item.0) }
                        } label: {
                            if liveQuality == item.0 {
                                Label(item.1, systemImage: "checkmark")
                            } else {
                                Text(item.1)
                            }
                        }
                    }
                } label: {
                    Image(systemName: "slider.horizontal.3")
                }
                Menu {
                    Button { showLiveShare = true } label: {
                        Label("系统分享", systemImage: "square.and.arrow.up")
                    }
                    Button { showLiveMessageShare = true } label: {
                        Label("分享到私信", systemImage: "paperplane")
                    }
                    Button { showShareDynamic = true } label: {
                        Label("分享到动态", systemImage: "square.and.pencil")
                    }
                    Button { showDanmakuSettings = true } label: {
                        Label("弹幕显示设置", systemImage: "textformat.size")
                    }
                    Button {
                        danmaku.removeAll()
                        likeMessage = "已清空弹幕"
                    } label: {
                        Label("清空弹幕", systemImage: "trash")
                    }
                    Button {
                        let cover = detail?.roomInfo?.cover ?? room.userCover ?? room.cover ?? ""
                        guard !cover.isEmpty else { likeMessage = "暂无直播封面"; return }
                        Task {
                            do {
                                try await ImageSaveHelper.saveRemoteImage(cover)
                                likeMessage = "封面已保存到相册"
                            } catch { likeMessage = error.localizedDescription }
                        }
                    } label: {
                        Label("保存封面到相册", systemImage: "square.and.arrow.down")
                    }
                } label: {
                    Image(systemName: "square.and.arrow.up")
                }
            }
        }
        .sheet(isPresented: $showDanmakuSettings) {
            LiveDanmakuSettingsSheet()
        }
        .sheet(isPresented: $showMoreRooms) {
            LiveMoreRoomsSheet(api: api) { newRoom in
                socket.disconnect()
                player?.pause()
                player = nil
                detail = nil
                danmaku.removeAll()
                superChats.removeAll()
                liked = false
                likeMessage = nil
                errorMessage = nil
                followingAnchor = false
                room = newRoom
                Task { await load() }
            }
        }
        .sheet(isPresented: $showLiveMessageShare) {
            let roomID = detail?.roomInfo?.roomId?.value ?? room.roomid?.value ?? 0
            let title = detail?.roomInfo?.title ?? room.title ?? "直播间"
            let cover = detail?.roomInfo?.cover ?? room.userCover ?? room.cover
            let author = detail?.anchorInfo?.baseInfo?.uname ?? room.uname ?? "主播"
            let authorID = detail?.anchorInfo?.baseInfo?.mid?.value ?? detail?.roomInfo?.uid?.value ?? room.uid?.value ?? 0
            LiveShareToMessageSheet(api: api, vault: vault, roomID: roomID, title: title, coverURL: cover, author: author, authorID: authorID)
        }
        .sheet(isPresented: $showShareDynamic) {
            let roomID = detail?.roomInfo?.roomId?.value ?? room.roomid?.value ?? 0
            let title = detail?.roomInfo?.title ?? room.title ?? "直播间"
            DynamicComposerSheet(api: api, vault: vault, initialText: "\(title)\nhttps://live.bilibili.com/\(roomID)") { }
        }
        .sheet(isPresented: $showLiveShare) {
            let roomID = detail?.roomInfo?.roomId?.value ?? room.roomid?.value ?? 0
            let title = detail?.roomInfo?.title ?? room.title ?? "B站直播间"
            let url = URL(string: "https://live.bilibili.com/\(roomID)") ?? URL(string: "https://live.bilibili.com")!
            ShareSheet(items: [title, url])
        }
        .sheet(isPresented: $showRank) {
            LiveContributionRankSheet(
                roomID: detail?.roomInfo?.roomId?.value ?? room.roomid?.value ?? 0,
                ruid: detail?.roomInfo?.uid?.value ?? room.uid?.value ?? 0,
                api: api
            )
        }
        .sheet(isPresented: $showVote) {
            LiveVoteSheet(
                roomID: detail?.roomInfo?.roomId?.value ?? room.roomid?.value ?? 0,
                api: api
            )
        }
        .sheet(isPresented: $showEmoticons) {
            LiveEmoticonSheet(
                roomID: detail?.roomInfo?.roomId?.value ?? room.roomid?.value ?? 0,
                api: api
            ) { emoticon, pkgType in
                if pkgType == 3 {
                    let text = (emoticon.emoji?.isEmpty == false) ? (emoticon.emoji ?? "") : (emoticon.des ?? "")
                    if !text.isEmpty { danmakuText += text }
                } else if let unique = emoticon.emoticonUnique, !unique.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty {
                    Task { await sendStandaloneEmoticon(unique) }
                } else {
                    likeMessage = "该独立表情缺少发送标识，无法发送"
                }
            }
        }
        .task { await load() }
        .onAppear { UIApplication.shared.isIdleTimerDisabled = true }
        .onDisappear {
            UIApplication.shared.isIdleTimerDisabled = false
            socket.disconnect()
            player?.pause()
            player = nil
        }
    }

    /// 切换直播清晰度（重新请求 getRoomPlayInfo 并替换播放器）
    private func switchLiveQuality(_ qn: Int) async {
        let roomID = detail?.roomInfo?.roomId?.value ?? room.roomid?.value ?? 0
        guard roomID > 0 else { return }
        do {
            guard let urlString = try await api.livePlayURL(roomID: roomID, quality: qn), let url = URL(string: urlString) else {
                likeMessage = "当前清晰度暂不可用"
                return
            }
            liveQuality = qn
            let p = AVPlayer(url: url)
            p.play()
            player = p
            likeMessage = "已切换清晰度"
        } catch {
            likeMessage = error.localizedDescription
        }
    }

    /// 发送独立大表情（上游 buildLiveEmoticonSendRequest：msg=emoticon_unique，dm_type=1，emoticonOptions="[object Object]"）
    private func sendStandaloneEmoticon(_ unique: String) async {
        let roomID = detail?.roomInfo?.roomId?.value ?? room.roomid?.value ?? 0
        guard roomID > 0 else { likeMessage = "缺少直播间房间号"; return }
        do {
            let result = try await api.sendLiveDanmaku(
                roomID: roomID, message: unique, dmType: 1, emoticonOptions: "[object Object]"
            )
            HapticSettings.shared.danmakuFeedback()
            likeMessage = result.audited ? "表情已发送，等待审核" : "表情已发送"
        } catch {
            likeMessage = error.localizedDescription
        }
    }

    /// 关注/取消关注主播（复用 /x/relation/modify）
    private func toggleAnchorFollow(_ anchorID: Int) async {
        guard vault.isLoggedIn else { likeMessage = "请先登录后关注主播"; return }
        do {
            _ = try await api.modifyRelation(fid: anchorID, follow: !followingAnchor)
            followingAnchor.toggle()
            HapticSettings.shared.followFeedback()
            likeMessage = followingAnchor ? "已关注主播" : "已取消关注主播"
        } catch {
            likeMessage = error.localizedDescription
        }
    }

    /// 点赞直播间（上游 clickLike / likeReportV3，WBI 签名表单）
    private func likeLive(roomID: Int) async {
        guard roomID > 0 else { return }
        guard vault.isLoggedIn else { likeMessage = "请先登录后点赞"; return }
        do {
            let anchorID = detail?.roomInfo?.uid?.value ?? room.uid?.value ?? 0
            _ = try await api.likeLiveRoom(roomID: roomID, anchorID: anchorID)
            liked = true
            HapticSettings.shared.likeFeedback()
            likeMessage = "已点赞直播间"
        } catch {
            likeMessage = error.localizedDescription
        }
    }

    /// 发送直播弹幕（上游 sendLiveDanmaku / msg/send）
    private func sendDanmaku() async {
        let text = danmakuText.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !text.isEmpty, !sendingDanmaku else { return }
        let roomID = detail?.roomInfo?.roomId?.value ?? room.roomid?.value ?? 0
        guard roomID > 0 else { likeMessage = "缺少直播间房间号"; return }
        sendingDanmaku = true
        do {
            let result = try await api.sendLiveDanmaku(roomID: roomID, message: text)
            danmakuText = ""
            HapticSettings.shared.danmakuFeedback()
            likeMessage = result.audited ? "弹幕已发送，等待审核" : "弹幕已发送"
        } catch {
            likeMessage = error.localizedDescription
        }
        sendingDanmaku = false
    }

    private func load() async {
        let roomID = room.roomid?.value ?? 0
        do {
            detail = try await api.liveRoomDetail(roomID: roomID)
            let anchorID = detail?.roomInfo?.uid?.value ?? room.uid?.value ?? 0
            if vault.isLoggedIn, anchorID > 0 {
                followingAnchor = (try? await api.relationFollowing(mid: anchorID)) ?? false
            }
            redPocket = try? await api.liveRedPocket(roomID: roomID)
            if vault.isLoggedIn {
                Task { _ = try? await api.reportLiveRoomEntry(roomID: roomID) }
            }
            guard let urlString = try await api.livePlayURL(roomID: roomID, quality: liveQuality), let url = URL(string: urlString) else {
                errorMessage = "当前直播间暂无可用 HLS 流"
                return
            }
            try? AVAudioSession.sharedInstance().setCategory(.playback, mode: .moviePlayback)
            try? AVAudioSession.sharedInstance().setActive(true)
            let p = AVPlayer(url: url)
            p.play()
            player = p
            socket.onSuperChat = { (sc: LiveSuperChatMessage) in
                Task { @MainActor in
                    self.superChats.append(sc)
                    if self.superChats.count > 10 { self.superChats.removeFirst(self.superChats.count - 10) }
                }
            }
            socket.onMessage = { (text: String) in
                let blocked = DanmakuFilterStore.shared.blocks(text)
                let jsBlocked = JSPluginRuntime.shared.shouldHideLiveDanmaku(text)
                if blocked || jsBlocked {
                    let lowered = text.lowercased()
                    let keyword = blocked ? DanmakuFilterStore.shared.keywords.first { !$0.isEmpty && lowered.contains($0) } : nil
                    Task { @MainActor in
                        FilterHistoryStore.shared.record(kind: "弹幕", reason: blocked ? "直播弹幕关键词屏蔽" : "JS 过滤器", text: text, keyword: keyword)
                    }
                    return
                }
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
