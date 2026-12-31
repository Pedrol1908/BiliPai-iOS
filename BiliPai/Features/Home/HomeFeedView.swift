import SwiftUI
import UIKit

struct HomeFeedView: View {
    @StateObject private var model: HomeFeedModel
    @State private var showSearch = false
    @State private var showListen = false
    @State private var showCategory = false
    @State private var showStory = false
    @State private var showWeekly = false
    @State private var selectingHome = false
    @State private var selectedHomeIDs: Set<String> = []
    @State private var batchHint: String?
    @ObservedObject private var appearance = AppearanceSettings.shared
    @ObservedObject private var lastPlayback = LastPlaybackStore.shared
    @ObservedObject private var wallpaper = HomeWallpaperStore.shared
    @ObservedObject private var sleepReminder = SleepReminderSettings.shared
    @State private var sleepClock = Date()
    @State private var resumeEntry: LastPlaybackEntry?
    let api: BiliAPI
    let vault: CredentialVault

    init(api: BiliAPI, vault: CredentialVault) {
        self.api = api
        self.vault = vault
        _model = StateObject(wrappedValue: HomeFeedModel(api: api))
    }

    var body: some View {
        NavigationStack {
            ScrollView {
                LazyVStack(spacing: 16) {
                    channelBar
                    if sleepReminder.shouldShow(now: sleepClock) {
                        sleepReminderBanner
                    }
                    if vault.startupAutoPlay, let last = lastPlayback.entry, !model.items.isEmpty {
                        resumeCard(last)
                    }
                    if model.channel == .recommend && !model.items.isEmpty {
                        heroCarousel
                    }
                    if let error = model.errorMessage, model.items.isEmpty {
                        FeedStateView(message: error) { Task { await model.reload() } }
                    } else {
                        videoGrid
                    }
                }
                .padding(.horizontal, 14)
                .padding(.bottom, 24)
            }
            .background {
                if wallpaper.enabled, let image = wallpaper.image {
                    GeometryReader { geo in
                        Image(uiImage: image)
                            .resizable()
                            .scaledToFill()
                            .frame(width: geo.size.width, height: geo.size.height)
                            .blur(radius: wallpaper.blurRadius)
                            .overlay(Color.black.opacity(wallpaper.dimAmount))
                            .clipped()
                    }
                    .ignoresSafeArea()
                }
            }
            .navigationTitle("BiliPai")
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    HStack(spacing: 14) {
                        Button { showSearch = true } label: {
                            Image(systemName: "magnifyingglass").foregroundStyle(.primary)
                        }
                        Button { showListen = true } label: {
                            Image(systemName: "headphones").foregroundStyle(.primary)
                        }
                        Button { showCategory = true } label: {
                            Image(systemName: "square.grid.2x2").foregroundStyle(.primary)
                        }
                        Button { showStory = true } label: {
                            Image(systemName: "rectangle.portrait.on.rectangle.portrait").foregroundStyle(.primary)
                        }
                        Button { showWeekly = true } label: {
                            Image(systemName: "calendar").foregroundStyle(.primary)
                        }
                    }
                }
            }
            .refreshable { await model.reload() }
            .onReceive(Timer.publish(every: 60, on: .main, in: .common).autoconnect()) { date in
                sleepClock = date
            }
            .task {
                if model.items.isEmpty { await model.reload() }
            }
            .navigationDestination(for: String.self) { bvid in
                VideoDetailView(bvid: bvid, api: api, vault: vault)
            }
            .sheet(isPresented: $showSearch) {
                SearchScreen(api: api, vault: vault)
            }
            .sheet(isPresented: $showWeekly) {
                NavigationStack {
                    WeeklySeriesView(api: api, vault: vault)
                }
            }
            .fullScreenCover(isPresented: $showListen) {
                ListenVideoMode(api: api, vault: vault, queue: model.items)
            }
            .fullScreenCover(item: $resumeEntry) { entry in
                VideoPlayerScreen(bvid: entry.bvid, cid: entry.cid, aid: entry.aid, title: entry.title, api: api, vault: vault, pages: [])
            }
            .fullScreenCover(isPresented: $showStory) {
                StoryFeedView(api: api, vault: vault)
            }
            .sheet(isPresented: $showCategory) {
                CategoryScreen(api: api, vault: vault)
            }
            .overlay {
                if appearance.eyeProtection {
                    Color.orange.opacity(appearance.eyeWarmth).ignoresSafeArea().allowsHitTesting(false)
                }
            }
            .overlay(alignment: .bottom) {
                VStack(spacing: 8) {
                    if selectingHome && !model.items.isEmpty {
                        HStack(spacing: 12) {
                            Text("已选 \(selectedHomeIDs.count)").font(.caption.weight(.semibold))
                            Button("全选") { selectedHomeIDs = Set(model.items.map { $0.id }) }
                            Button("批量缓存") { batchCacheSelected() }.disabled(selectedHomeIDs.isEmpty)
                        }
                        .font(.caption.weight(.semibold))
                        .padding(.horizontal, 14).padding(.vertical, 9)
                        .background(.ultraThinMaterial, in: Capsule())
                    }
                    if let batchHint {
                        Text(batchHint)
                            .font(.caption.weight(.semibold))
                            .padding(.horizontal, 14).padding(.vertical, 8)
                            .background(.ultraThinMaterial, in: Capsule())
                    }
                }
                .padding(.bottom, 16)
            }
        }
    }

    private func batchCacheSelected() {
        let targets = model.items.filter { selectedHomeIDs.contains($0.id) }
        guard !targets.isEmpty, let manager = DownloadManager.shared else { return }
        Task {
            let count = await manager.batchEnqueue(targets, quality: 64, limit: 20)
            batchHint = count > 0 ? "已加入离线队列 \(count) 个" : "没有可缓存的视频"
            if count > 0 {
                selectedHomeIDs.removeAll()
                selectingHome = false
            }
        }
    }

    private var sleepReminderBanner: some View {
        HStack(spacing: 10) {
            Image(systemName: "moon.stars.fill")
                .font(.title3)
                .foregroundStyle(BiliPalette.sky)
            VStack(alignment: .leading, spacing: 2) {
                Text("夜深了，该休息啦").font(.subheadline.weight(.semibold))
                Text("已到提醒时间 \(sleepReminder.bedtimeText)，放下手机早点休息吧")
                    .font(.caption2).foregroundStyle(.secondary)
            }
            Spacer(minLength: 4)
            VStack(alignment: .trailing, spacing: 6) {
                if appearance.themeMode != "dark" {
                    Button("切换深色") {
                        appearance.themeMode = "dark"
                    }
                    .font(.caption2.weight(.semibold))
                    .buttonStyle(.bordered)
                    .tint(BiliPalette.sky)
                }
                Button("今晚不再提醒") {
                    sleepReminder.dismissTonight()
                }
                .font(.caption2)
                .buttonStyle(.plain)
                .foregroundStyle(.secondary)
            }
        }
        .padding(12)
        .glassSurface(radius: 14)
    }

    private func resumeCard(_ entry: LastPlaybackEntry) -> some View {
        Button {
            resumeEntry = entry
        } label: {
            HStack(spacing: 12) {
                Image(systemName: "play.circle.fill").font(.title2).foregroundStyle(BiliPalette.rose)
                VStack(alignment: .leading, spacing: 2) {
                    Text("继续播放").font(.caption2.weight(.semibold)).foregroundStyle(BiliPalette.rose)
                    Text(entry.title).font(.subheadline.weight(.semibold)).lineLimit(1)
                    Text("上次看到 \(Self.timeText(entry.time))").font(.caption2).foregroundStyle(.secondary)
                }
                Spacer()
                Button { lastPlayback.clear() } label: {
                    Image(systemName: "xmark.circle.fill").foregroundStyle(.secondary)
                }
                .buttonStyle(.plain)
            }
            .padding(12)
            .glassSurface(radius: 14)
        }
        .buttonStyle(.plain)
    }

    private static func timeText(_ t: TimeInterval) -> String {
        let total = max(0, Int(t))
        return String(format: "%d:%02d", total / 60, total % 60)
    }

    private var channelBar: some View {
        HStack(spacing: 8) {
            ForEach(HomeChannel.allCases) { channel in
                Button {
                    withAnimation(.snappy) {
                        _ = Task { await model.select(channel) }
                    }
                } label: {
                    Text(channel.rawValue)
                        .font(.subheadline.weight(model.channel == channel ? .bold : .medium))
                        .foregroundStyle(model.channel == channel ? .white : .primary)
                        .padding(.horizontal, 16)
                        .padding(.vertical, 8)
                        .background {
                            if model.channel == channel {
                                Capsule().fill(BiliPalette.brandGradient)
                            } else {
                                Capsule().fill(.ultraThinMaterial)
                            }
                        }
                }
                .buttonStyle(.plain)
            }
            Button(selectingHome ? "完成" : "多选") {
                selectingHome.toggle()
                selectedHomeIDs.removeAll()
            }
            .font(.caption.weight(.semibold))
            .foregroundStyle(BiliPalette.rose)
            .buttonStyle(.plain)
            if model.channel == .recommend {
                Spacer()
                Button {
                    Task { await model.shuffle() }
                } label: {
                    Label("换一换", systemImage: "arrow.triangle.2.circlepath")
                        .font(.caption.weight(.semibold))
                        .foregroundStyle(BiliPalette.rose)
                }
                .buttonStyle(.plain)
            } else if model.channel == .ranking {
                Spacer()
                Menu {
                    ForEach(Self.rankingOptions, id: \.0) { option in
                        Button {
                            Task { await model.selectRanking(rid: option.0) }
                        } label: {
                            if model.rankingRid == option.0 {
                                Label(option.1, systemImage: "checkmark")
                            } else {
                                Text(option.1)
                            }
                        }
                    }
                } label: {
                    Label(Self.rankingName(model.rankingRid), systemImage: "chart.bar")
                        .font(.caption.weight(.semibold))
                        .foregroundStyle(BiliPalette.rose)
                }
            } else {
                Spacer()
            }
        }
        .padding(.top, 4)
    }

    private static let rankingOptions: [(Int, String)] = [
        (0, "全站"), (1, "动画"), (13, "番剧"), (167, "国创"), (3, "音乐"), (129, "舞蹈"),
        (4, "游戏"), (36, "知识"), (188, "科技"), (234, "运动"), (223, "汽车"), (160, "生活"),
        (211, "美食"), (217, "动物"), (119, "鬼畜"), (155, "时尚"), (5, "娱乐"), (181, "影视"),
        (177, "纪录片"), (23, "电影"), (11, "电视剧")
    ]

    private static func rankingName(_ rid: Int) -> String {
        rankingOptions.first(where: { $0.0 == rid })?.1 ?? "全站"
    }

    private var heroCarousel: some View {
        TabView {
            ForEach(model.items.prefix(3)) { item in
                NavigationLink(value: item.bvid ?? "") {
                    ZStack(alignment: .bottomLeading) {
                        PosterImage(url: item.pic, ratio: 2.0, cornerRadius: 20)
                        LinearGradient(colors: [.clear, .black.opacity(0.78)], startPoint: .center, endPoint: .bottom)
                        VStack(alignment: .leading, spacing: 6) {
                            PillTag(text: "编辑精选", tint: BiliPalette.rose)
                            Text(item.title ?? "")
                                .font(.headline)
                                .foregroundStyle(.white)
                                .lineLimit(2)
                        }
                        .padding(14)
                    }
                }
                .buttonStyle(.plain)
            }
        }
        .frame(height: 190)
        .tabViewStyle(.page(indexDisplayMode: .automatic))
    }

    private struct KeyedHomeFeedItem: Identifiable {
        let id: String
        let item: FeedItem
    }

    private var keyedItems: [KeyedHomeFeedItem] {
        model.items.enumerated().map { index, item in
            let key = VideoLazyKeyPolicy.resolveIndexedVideoLazyKey(
                namespace: "home",
                index: index,
                bvid: item.bvid,
                aid: Int64(item.aid?.value ?? 0),
                cid: Int64(item.cid?.value ?? 0)
            )
            return KeyedHomeFeedItem(id: key, item: item)
        }
    }

    private var videoGrid: some View {
        LazyVGrid(columns: [GridItem(.adaptive(minimum: 160), spacing: 14)], spacing: 18) {
            ForEach(keyedItems) { keyed in
                let item = keyed.item
                if selectingHome {
                    Button {
                        if selectedHomeIDs.contains(item.id) { selectedHomeIDs.remove(item.id) } else { selectedHomeIDs.insert(item.id) }
                    } label: {
                        VideoCard(item: item)
                            .overlay(alignment: .topTrailing) {
                                Image(systemName: selectedHomeIDs.contains(item.id) ? "checkmark.circle.fill" : "circle")
                                    .font(.title3)
                                    .foregroundStyle(selectedHomeIDs.contains(item.id) ? BiliPalette.rose : .white)
                                    .padding(6)
                            }
                            .overlay {
                                RoundedRectangle(cornerRadius: 12, style: .continuous)
                                    .stroke(selectedHomeIDs.contains(item.id) ? BiliPalette.rose : Color.clear, lineWidth: 2)
                            }
                    }
                    .buttonStyle(.plain)
                } else {
                    NavigationLink(value: item.bvid ?? "") {
                        VideoCard(item: item)
                    }
                    .buttonStyle(.plain)
                    .contextMenu {
                        Button(role: .destructive) {
                            withAnimation { model.dismiss(item) }
                        } label: {
                            Label("不感兴趣", systemImage: "hand.thumbsdown")
                        }
                    }
                    .task {
                        if item == model.items.last { await model.loadMore() }
                    }
                }
            }
        }
    }
}

struct VideoCard: View {
    let item: FeedItem
    @ObservedObject private var displayPrefs = ContentDisplayPreferences.shared

    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            ZStack(alignment: .bottomTrailing) {
                PosterImage(url: item.pic)
                if displayPrefs.showDuration, let duration = item.duration?.value, duration > 0 {
                    Text(videoDuration(duration))
                        .font(.caption2.monospacedDigit())
                        .foregroundStyle(.white)
                        .padding(.horizontal, 5)
                        .padding(.vertical, 2)
                        .background(.black.opacity(0.65), in: Capsule())
                        .padding(6)
                }
            }
            Text(item.title ?? "")
                .font(.subheadline.weight(.medium))
                .lineLimit(2)
                .foregroundStyle(.primary)
                .frame(maxWidth: .infinity, alignment: .leading)
            if displayPrefs.showUpName || displayPrefs.showViewCount {
                HStack(spacing: 6) {
                    if displayPrefs.showUpName {
                        Text(item.owner?.name ?? "UP主")
                            .font(.caption)
                            .foregroundStyle(.secondary)
                            .lineLimit(1)
                    }
                    Spacer()
                    if displayPrefs.showViewCount {
                        MetricText(symbol: "play", value: compactCount(item.stat?.view?.value ?? 0))
                    }
                }
            }
        }
    }
}