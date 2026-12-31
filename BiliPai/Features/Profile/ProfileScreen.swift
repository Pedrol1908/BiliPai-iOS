import SwiftUI

struct ProfileScreen: View {
    let api: BiliAPI
    @ObservedObject var vault: CredentialVault
    @StateObject private var model: ProfileModel
    @State private var showLogin = false
    @State private var showSettings = false
    @State private var showCookieImport = false
    @State private var showAppearance = false
    @State private var showAbout = false
    @State private var editingFolder: FavoriteFolder?
    @State private var showFolderEditor = false
    @State private var selectingHistory = false
    @State private var selectedHistoryIDs: Set<String> = []
    @State private var showBatchHistoryConfirm = false
    @State private var folderQuery = ""
    @State private var historyFilter = 0

    private var filteredHistory: [HistoryEntry] {
        guard historyFilter != 0 else { return model.history }
        return model.history.filter { entry in
            let business = entry.history?.business ?? "archive"
            switch historyFilter {
            case 1: return business == "archive"
            case 2: return business == "pgc"
            case 3: return business == "live"
            case 4: return business == "article"
            default: return true
            }
        }
    }

    private var trimmedFolderQuery: String { folderQuery.trimmingCharacters(in: .whitespacesAndNewlines) }

    private var filteredFolders: [FavoriteFolder] {
        let q = trimmedFolderQuery
        guard !q.isEmpty else { return model.folders }
        return model.folders.filter { ($0.title ?? "").localizedCaseInsensitiveContains(q) || ($0.intro ?? "").localizedCaseInsensitiveContains(q) }
    }

    private var filteredCollectedFolders: [FavoriteFolder] {
        let q = trimmedFolderQuery
        guard !q.isEmpty else { return model.collectedFolders }
        return model.collectedFolders.filter { ($0.title ?? "").localizedCaseInsensitiveContains(q) || ($0.intro ?? "").localizedCaseInsensitiveContains(q) }
    }
    @ObservedObject private var speedOptions = SpeedOptionsStore.shared
    @ObservedObject private var cdnPref = CdnPreferenceStore.shared

    init(api: BiliAPI, vault: CredentialVault) {
        self.api = api
        self.vault = vault
        _model = StateObject(wrappedValue: ProfileModel(api: api, vault: vault))
    }

    var body: some View {
        NavigationStack {
            ScrollView {
                LazyVStack(spacing: 18) {
                    accountCard
                    quickEntries
                    if AnnualReportPolicy.isAvailable() { annualReportBanner }
                    if vault.isLoggedIn {
                        historySection
                        if !model.folders.isEmpty || !model.collectedFolders.isEmpty { favoriteSection }
                    }
                    settingsShortcut
                    appearanceShortcut
                    aboutShortcut
                }
                .padding(14)
            }
            .navigationTitle("我的")
            .refreshable { await model.load() }
            .task { await model.load() }
            .sheet(isPresented: $showLogin) {
                QRLoginSheet(api: api, vault: vault) { showLogin = false }
            }
            .sheet(isPresented: $showSettings) { settingsSheet }
            .sheet(isPresented: $showCookieImport) {
                CredentialImportSheet(vault: vault) { showCookieImport = false }
            }
            .sheet(isPresented: $showAppearance) { AppearanceSettingsSheet(api: api, vault: vault) }
            .sheet(isPresented: $showAbout) { AboutView() }
            .sheet(isPresented: $showFolderEditor) {
                FavoriteFolderEditorSheet(api: api, folder: editingFolder) {
                    Task { await model.load() }
                }
            }
            .navigationDestination(for: String.self) { bvid in
                VideoDetailView(bvid: bvid, api: api, vault: vault)
            }
            .alert("删除选中的 \(selectedHistoryIDs.count) 条历史？", isPresented: $showBatchHistoryConfirm) {
                Button("删除", role: .destructive) {
                    let targets = model.history.filter { selectedHistoryIDs.contains($0.id) }
                    Task {
                        _ = await model.removeManyHistory(targets)
                        selectedHistoryIDs.removeAll()
                    }
                }
                Button("取消", role: .cancel) {}
            }
        }
    }

    private var accountCard: some View {
        HStack(spacing: 14) {
            ZStack {
                Circle().fill(BiliPalette.brandGradient)
                if let face = vault.profile?.avatar, let url = URL(string: face) {
                    AsyncImage(url: url) { phase in
                        if case .success(let img) = phase { img.resizable().scaledToFill() }
                    }
                    .clipShape(Circle())
                } else {
                    Image(systemName: "person.fill").font(.title).foregroundStyle(.white)
                }
            }
            .frame(width: 62, height: 62)
            VStack(alignment: .leading, spacing: 4) {
                Text(vault.profile?.name ?? "未登录")
                    .font(.title3.weight(.bold))
                Text(vault.isLoggedIn ? "已登录 · 可观看高清与同步历史" : "扫码登录解锁完整体验")
                    .font(.caption).foregroundStyle(.secondary)
            }
            Spacer()
            Button(vault.isLoggedIn ? "退出" : "登录") {
                if vault.isLoggedIn { vault.signOut() }
                else { showLogin = true }
            }
            .buttonStyle(.borderedProminent)
            .tint(vault.isLoggedIn ? .secondary : BiliPalette.rose)
        }
        .padding(16)
        .glassSurface(radius: 20)
    }

    private var annualReportBanner: some View {
        NavigationLink {
            if let url = AnnualReportPolicy.reportURL {
                WebScreen(url: url, title: "年度报告")
            }
        } label: {
            HStack(spacing: 12) {
                Image(systemName: "sparkles").foregroundStyle(BiliPalette.rose)
                VStack(alignment: .leading, spacing: 2) {
                    Text("Bilibili 2026 年度报告").font(.subheadline.weight(.semibold))
                    Text("活动期间可查看，点击进入官方页面").font(.caption2).foregroundStyle(.secondary)
                }
                Spacer()
                Image(systemName: "chevron.right").font(.caption2).foregroundStyle(.secondary)
            }
            .padding(12)
            .glassSurface(radius: 14)
        }
        .buttonStyle(.plain)
    }

    private var quickEntries: some View {
        HStack(spacing: 10) {
            NavigationLink {
                MessageScreen(api: api, vault: vault)
            } label: {
                quickEntry("bubble.left.and.bubble.right", "消息", BiliPalette.rose)
            }
            .buttonStyle(.plain)
            NavigationLink {
                if let manager = DownloadManager.shared { DownloadScreen(manager: manager) }
            } label: {
                quickEntry("arrow.down.circle", "离线缓存", BiliPalette.sky)
            }
            .buttonStyle(.plain)
            NavigationLink {
                WatchLaterScreen(api: api, vault: vault)
            } label: {
                quickEntry("clock.arrow.circlepath", "稍后再看", BiliPalette.violet)
            }
            .buttonStyle(.plain)
            NavigationLink {
                EsportsScreen(api: api, vault: vault)
            } label: {
                quickEntry("trophy.fill", "赛事", .orange)
            }
            .buttonStyle(.plain)
            NavigationLink {
                LocalAudioLibrarySheet()
            } label: {
                quickEntry("music.note", "本地音乐", .green)
            }
            .buttonStyle(.plain)
        }
    }

    private func quickEntry(_ icon: String, _ title: String, _ tint: Color) -> some View {
        VStack(spacing: 6) {
            Image(systemName: icon).font(.title3).foregroundStyle(tint)
            Text(title).font(.caption2).foregroundStyle(.primary)
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, 12)
        .glassSurface(radius: 14)
    }

    private var historySection: some View {
        VStack(alignment: .leading, spacing: 10) {
            HStack {
                Text("观看历史").font(.headline)
                Spacer()
                if !model.history.isEmpty {
                    Button(selectingHistory ? "完成" : "多选") {
                        selectingHistory.toggle()
                        selectedHistoryIDs.removeAll()
                    }
                    .font(.caption).foregroundStyle(.secondary)
                    Button("清空") { Task { await model.clearHistory() } }
                        .font(.caption).foregroundStyle(.secondary)
                }
            }
            HStack(spacing: 8) {
                TextField("搜索观看历史", text: $model.historyKeyword)
                    .textFieldStyle(.roundedBorder)
                    .onSubmit { Task { await model.searchHistory() } }
                Button {
                    Task { await model.searchHistory() }
                } label: {
                    Image(systemName: "magnifyingglass").foregroundStyle(BiliPalette.rose)
                }
                if model.searchingHistory { ProgressView().scaleEffect(0.7) }
            }
            Picker("历史类型", selection: $historyFilter) {
                Text("全部").tag(0)
                Text("视频").tag(1)
                Text("番剧").tag(2)
                Text("直播").tag(3)
                Text("专栏").tag(4)
            }
            .pickerStyle(.segmented)
            .onChange(of: historyFilter) { _, _ in selectedHistoryIDs.removeAll() }
            if selectingHistory && !filteredHistory.isEmpty {
                HStack(spacing: 12) {
                    Text("已选 \(selectedHistoryIDs.count)").font(.caption.weight(.semibold))
                    Button("全选") { selectedHistoryIDs = Set(filteredHistory.map { $0.id }) }
                    Button("删除选中") { if !selectedHistoryIDs.isEmpty { showBatchHistoryConfirm = true } }
                        .disabled(selectedHistoryIDs.isEmpty)
                }
                .font(.caption)
            }
            if model.history.isEmpty {
                Text("暂无历史记录").font(.footnote).foregroundStyle(.secondary)
            } else if filteredHistory.isEmpty {
                Text("该类型暂无历史记录").font(.footnote).foregroundStyle(.secondary)
            } else {
                ForEach(filteredHistory) { entry in
                    if selectingHistory {
                        Button {
                            if selectedHistoryIDs.contains(entry.id) { selectedHistoryIDs.remove(entry.id) } else { selectedHistoryIDs.insert(entry.id) }
                        } label: {
                            HStack(spacing: 8) {
                                Image(systemName: selectedHistoryIDs.contains(entry.id) ? "checkmark.circle.fill" : "circle")
                                    .foregroundStyle(selectedHistoryIDs.contains(entry.id) ? BiliPalette.rose : .secondary)
                                PosterImage(url: entry.displayPic, ratio: 16 / 9, cornerRadius: 8).frame(width: 96)
                                VStack(alignment: .leading, spacing: 5) {
                                    Text(entry.title ?? "").font(.subheadline.weight(.medium)).lineLimit(2)
                                    Text(entry.displayAuthor ?? "UP主").font(.caption).foregroundStyle(.secondary)
                                }
                                Spacer()
                            }
                        }
                        .buttonStyle(.plain)
                    } else {
                        HStack(spacing: 8) {
                            NavigationLink(value: entry.displayBvid ?? "") {
                                HStack(spacing: 10) {
                                    PosterImage(url: entry.displayPic, ratio: 16 / 9, cornerRadius: 8).frame(width: 96)
                                    VStack(alignment: .leading, spacing: 5) {
                                        Text(entry.title ?? "").font(.subheadline.weight(.medium)).lineLimit(2)
                                        Text(entry.displayAuthor ?? "UP主").font(.caption).foregroundStyle(.secondary)
                                    }
                                    Spacer()
                                }
                            }
                            .buttonStyle(.plain)
                            Button {
                                Task { await model.removeHistory(entry) }
                            } label: {
                                Image(systemName: "trash").font(.caption).foregroundStyle(.secondary)
                            }
                            .buttonStyle(.plain)
                        }
                    }
                }
            }
        }
    }

    private var favoriteSection: some View {
        VStack(alignment: .leading, spacing: 10) {
            HStack {
                Text("我的收藏夹").font(.headline)
                Spacer()
                Button {
                    editingFolder = nil
                    showFolderEditor = true
                } label: {
                    Label("新建", systemImage: "plus").font(.caption.weight(.semibold))
                }
                .buttonStyle(.plain)
                .foregroundStyle(BiliPalette.rose)
            }
            if let folderError = model.folderError {
                Text(folderError).font(.caption).foregroundStyle(.orange)
            }
            HStack(spacing: 8) {
                Image(systemName: "magnifyingglass").font(.caption).foregroundStyle(.secondary)
                TextField("搜索收藏夹", text: $folderQuery).font(.caption)
                if !folderQuery.isEmpty {
                    Button { folderQuery = "" } label: { Image(systemName: "xmark.circle.fill").font(.caption).foregroundStyle(.secondary) }.buttonStyle(.plain)
                }
            }
            .padding(.horizontal, 10).padding(.vertical, 6)
            .background(.ultraThinMaterial, in: Capsule())
            if filteredFolders.isEmpty && filteredCollectedFolders.isEmpty && !trimmedFolderQuery.isEmpty {
                Text("没有匹配的收藏夹").font(.footnote).foregroundStyle(.secondary)
            }
            ForEach(filteredFolders) { folder in
                HStack(spacing: 6) {
                    NavigationLink {
                        FavFolderScreen(folder: folder, api: api, vault: vault)
                    } label: {
                        HStack {
                            Image(systemName: "folder.fill").foregroundStyle(BiliPalette.rose)
                            VStack(alignment: .leading, spacing: 2) {
                                Text(folder.title ?? "").font(.subheadline)
                                if let intro = folder.intro, !intro.isEmpty {
                                    Text(intro).font(.caption2).foregroundStyle(.secondary).lineLimit(1)
                                }
                            }
                            Spacer()
                            Text("\(folder.mediaCount?.value ?? 0)").font(.caption).foregroundStyle(.secondary)
                            Image(systemName: "chevron.right").font(.caption2).foregroundStyle(.secondary)
                        }
                        .contentShape(Rectangle())
                    }
                    .buttonStyle(.plain)
                    Menu {
                        Button {
                            editingFolder = folder
                            showFolderEditor = true
                        } label: { Label("编辑", systemImage: "pencil") }
                        Button(role: .destructive) {
                            Task { await model.deleteFolder(folder) }
                        } label: { Label("删除", systemImage: "trash") }
                    } label: {
                        Image(systemName: "ellipsis").font(.caption).foregroundStyle(.secondary)
                            .frame(width: 28, height: 28)
                    }
                }
                .padding(12)
                .glassSurface(radius: 12)
            }
            if !filteredCollectedFolders.isEmpty {
                Text("收藏的收藏夹").font(.subheadline.weight(.semibold)).padding(.top, 6)
                ForEach(filteredCollectedFolders) { folder in
                    HStack(spacing: 6) {
                        NavigationLink {
                            FavFolderScreen(folder: folder, api: api, vault: vault)
                        } label: {
                            HStack {
                                Image(systemName: "star.square.fill").foregroundStyle(BiliPalette.sky)
                                VStack(alignment: .leading, spacing: 2) {
                                    Text(folder.title ?? "").font(.subheadline)
                                    if let intro = folder.intro, !intro.isEmpty {
                                        Text(intro).font(.caption2).foregroundStyle(.secondary).lineLimit(1)
                                    }
                                }
                                Spacer()
                                Text("\(folder.mediaCount?.value ?? 0)").font(.caption).foregroundStyle(.secondary)
                                Image(systemName: "chevron.right").font(.caption2).foregroundStyle(.secondary)
                            }
                            .contentShape(Rectangle())
                        }
                        .buttonStyle(.plain)
                        Menu {
                            Button(role: .destructive) {
                                Task { await model.unfavoriteFolder(folder) }
                            } label: { Label("取消收藏", systemImage: "star.slash") }
                        } label: {
                            Image(systemName: "ellipsis").font(.caption).foregroundStyle(.secondary)
                                .frame(width: 28, height: 28)
                        }
                    }
                    .padding(12)
                    .glassSurface(radius: 12)
                }
            }
        }
    }

    private var settingsShortcut: some View {
        Button { showSettings = true } label: {
            HStack {
                Label("播放与弹幕设置", systemImage: "slider.horizontal.3")
                Spacer()
                Image(systemName: "chevron.right").foregroundStyle(.secondary)
            }
            .padding(14)
            .glassSurface(radius: 14)
        }
        .buttonStyle(.plain)
    }

    private var appearanceShortcut: some View {
        Button { showAppearance = true } label: {
            HStack {
                Label("外观与插件规则", systemImage: "paintbrush")
                Spacer()
                Image(systemName: "chevron.right").foregroundStyle(.secondary)
            }
            .padding(14)
            .glassSurface(radius: 14)
        }
        .buttonStyle(.plain)
    }

    private var aboutShortcut: some View {
        Button { showAbout = true } label: {
            HStack {
                Label("关于与隐私", systemImage: "info.circle")
                Spacer()
                Image(systemName: "chevron.right").foregroundStyle(.secondary)
            }
            .padding(14)
            .glassSurface(radius: 14)
        }
        .buttonStyle(.plain)
    }

    private var settingsSheet: some View {
        NavigationStack {
            Form {
                Section("画质偏好") {
                    Picker("默认清晰度", selection: $vault.preferredQuality) {
                        Text("480P").tag(32)
                        Text("720P").tag(64)
                        Text("1080P").tag(80)
                        Text("1080P+").tag(112)
                        Text("4K").tag(116)
                    }
                    Toggle("自动最高画质", isOn: $vault.autoHighestQuality)
                    Picker("CDN 线路偏好", selection: $cdnPref.mode) {
                        Text("自动（主线路）").tag("auto")
                        Text("备用线路优先").tag("backup")
                    }
                }
                Section("账号") {
                    NavigationLink {
                        LoginActivityView(api: api, vault: vault)
                    } label: {
                        Label("登录活动", systemImage: "key.horizontal")
                    }
                    NavigationLink {
                        PersonalRecapView(api: api)
                    } label: {
                        Label("观看回顾", systemImage: "chart.bar.fill")
                    }
                }
                Section("播放") {
                    Picker("默认倍速", selection: $vault.defaultRate) {
                        Text("0.75x").tag(0.75)
                        Text("1.0x").tag(1.0)
                        Text("1.25x").tag(1.25)
                        Text("1.5x").tag(1.5)
                        Text("2.0x").tag(2.0)
                    }
                    Toggle("自动连播下一P", isOn: $vault.autoPlayNext)
                    Toggle("记住上次倍速", isOn: $vault.rememberLastRate)
                    Toggle("长按画面 2 倍速", isOn: $vault.longPressSpeed)
                    Toggle("进入视频自动播放", isOn: $vault.autoPlayOnOpen)
                    Toggle("后台播放", isOn: $vault.backgroundPlayback)
                    Toggle("播放时暂停其他应用的声音", isOn: $vault.audioFocusEnabled)
                    Toggle("定时结束前渐弱淡出", isOn: $vault.sleepFadeEnabled)
                    Toggle("进入听视频时自动续播", isOn: $vault.listenAutoResume)
                    Toggle("重新打开后继续播放", isOn: $vault.startupAutoPlay)
                    Picker("淡出时长", selection: $vault.sleepFadeDuration) {
                        ForEach(ListenModeModel.fadePresets, id: \.self) { sec in
                            Text("\(sec) 秒").tag(sec)
                        }
                    }
                    .disabled(!vault.sleepFadeEnabled)
                    Toggle("继续播放提示", isOn: $vault.showResumeNotice)
                    Toggle("显示详情页相关推荐", isOn: $vault.showDetailRelatedVideos)
                }
                Section("倍速菜单") {
                    ForEach(speedOptions.options, id: \.self) { rate in
                        HStack {
                            Text(String(format: "%.2fx", rate)).font(.subheadline)
                            Spacer()
                            Button(role: .destructive) {
                                speedOptions.remove(rate)
                            } label: {
                                Image(systemName: "minus.circle")
                            }
                            .buttonStyle(.plain)
                            .disabled(speedOptions.options.count <= 1)
                        }
                    }
                    Menu("添加倍速") {
                        ForEach(SpeedOptionsStore.presets.filter { preset in !speedOptions.options.contains(where: { abs($0 - preset) < 0.001 }) }, id: \.self) { rate in
                            Button(String(format: "%.2fx", rate)) {
                                speedOptions.add(rate)
                            }
                        }
                    }
                }
                Section("弹幕") {
                    Toggle("显示弹幕", isOn: $vault.danmakuEnabled)
                    VStack(alignment: .leading) {
                        Text("弹幕不透明度 \(Int(vault.danmakuOpacity * 100))%")
                            .font(.caption).foregroundStyle(.secondary)
                        Slider(value: $vault.danmakuOpacity, in: 0.3...1.0)
                    }
                    VStack(alignment: .leading) {
                        Text("弹幕字号 \(Int(vault.danmakuFontScale * 100))%")
                            .font(.caption).foregroundStyle(.secondary)
                        Slider(value: $vault.danmakuFontScale, in: 0.7...1.5, step: 0.1)
                    }
                    VStack(alignment: .leading) {
                        Text("弹幕速度 \(String(format: "%.1f", vault.danmakuSpeed))x")
                            .font(.caption).foregroundStyle(.secondary)
                        Slider(value: $vault.danmakuSpeed, in: 0.5...2.0, step: 0.1)
                    }
                    VStack(alignment: .leading) {
                        Text("弹幕显示区域 \(Int(vault.danmakuDisplayArea * 100))%")
                            .font(.caption).foregroundStyle(.secondary)
                        Slider(value: $vault.danmakuDisplayArea, in: 0.125...1.0, step: 0.125)
                    }
                    VStack(alignment: .leading) {
                        Text("弹幕行高 \(String(format: "%.1f", vault.danmakuLineHeight))")
                            .font(.caption).foregroundStyle(.secondary)
                        Slider(value: $vault.danmakuLineHeight, in: 1.0...1.8, step: 0.1)
                    }
                    VStack(alignment: .leading) {
                        Text("顶部/底部弹幕停留 \(Int(vault.danmakuStaticDuration)) 秒")
                            .font(.caption).foregroundStyle(.secondary)
                        Slider(value: $vault.danmakuStaticDuration, in: 2...10, step: 1)
                    }
                    Toggle("滚动弹幕", isOn: $vault.danmakuAllowScroll)
                    Toggle("顶部弹幕", isOn: $vault.danmakuAllowTop)
                    Toggle("底部弹幕", isOn: $vault.danmakuAllowBottom)
                    Toggle("彩色弹幕", isOn: $vault.danmakuAllowColorful)
                    Toggle("特殊弹幕", isOn: $vault.danmakuAllowSpecial)
                    Toggle("顶部/底部弹幕转为滚动", isOn: $vault.danmakuStaticToScroll)
                    Toggle("海量弹幕模式", isOn: $vault.danmakuMassiveMode)
                    Toggle("合并重复弹幕", isOn: $vault.danmakuMergeDuplicates)
                    if vault.danmakuMergeDuplicates {
                        Picker("合并窗口", selection: $vault.danmakuMergeWindow) {
                            ForEach([5, 10, 15, 30], id: \.self) { sec in
                                Text("\(sec) 秒").tag(sec)
                            }
                        }
                    }
                    NavigationLink {
                        DanmakuFilterSettingsView()
                    } label: {
                        Label("弹幕关键词屏蔽", systemImage: "text.badge.xmark")
                    }
                }
                Section("评论屏蔽") {
                    NavigationLink {
                        CommentBlockSettingsView(vault: vault)
                    } label: {
                        Label("评论本地屏蔽规则", systemImage: "hand.raised")
                    }
                }
                Section("账号") {
                    Button("重新扫码登录") { showSettings = false; showLogin = true }
                    Button("导入 Cookie 登录") { showSettings = false; showCookieImport = true }
                    Button("清除本地登录态", role: .destructive) { vault.signOut() }
                }
            }
            .navigationTitle("设置")
            .toolbar { ToolbarItem(placement: .topBarTrailing) { Button("完成") { showSettings = false } } }
        }
    }
}