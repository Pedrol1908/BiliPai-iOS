import SwiftUI

struct ProfileScreen: View {
    let api: BiliAPI
    @ObservedObject var vault: CredentialVault
    @StateObject private var model: ProfileModel
    @State private var showLogin = false
    @State private var showSettings = false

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
                    if vault.isLoggedIn {
                        historySection
                        if !model.folders.isEmpty { favoriteSection }
                    }
                    settingsShortcut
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
            .navigationDestination(for: String.self) { bvid in
                VideoDetailView(bvid: bvid, api: api, vault: vault)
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

    private var historySection: some View {
        VStack(alignment: .leading, spacing: 10) {
            Text("观看历史").font(.headline)
            if model.history.isEmpty {
                Text("暂无历史记录").font(.footnote).foregroundStyle(.secondary)
            } else {
                ForEach(model.history) { entry in
                    NavigationLink(value: entry.bvid ?? "") {
                        HStack(spacing: 10) {
                            PosterImage(url: entry.pic, ratio: 16 / 9, cornerRadius: 8).frame(width: 96)
                            VStack(alignment: .leading, spacing: 5) {
                                Text(entry.title ?? "").font(.subheadline.weight(.medium)).lineLimit(2)
                                Text(entry.owner?.name ?? "UP主").font(.caption).foregroundStyle(.secondary)
                            }
                            Spacer()
                        }
                    }
                    .buttonStyle(.plain)
                }
            }
        }
    }

    private var favoriteSection: some View {
        VStack(alignment: .leading, spacing: 10) {
            Text("我的收藏夹").font(.headline)
            ForEach(model.folders) { folder in
                HStack {
                    Image(systemName: "folder.fill").foregroundStyle(BiliPalette.rose)
                    Text(folder.title ?? "").font(.subheadline)
                    Spacer()
                    Text("\(folder.mediaCount?.value ?? 0)").font(.caption).foregroundStyle(.secondary)
                }
                .padding(12)
                .glassSurface(radius: 12)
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
                }
                Section("弹幕") {
                    Toggle("显示弹幕", isOn: $vault.danmakuEnabled)
                    VStack(alignment: .leading) {
                        Text("弹幕不透明度 \(Int(vault.danmakuOpacity * 100))%")
                            .font(.caption).foregroundStyle(.secondary)
                        Slider(value: $vault.danmakuOpacity, in: 0.3...1.0)
                    }
                }
                Section("账号") {
                    Button("重新扫码登录") { showSettings = false; showLogin = true }
                    Button("清除本地登录态", role: .destructive) { vault.signOut() }
                }
            }
            .navigationTitle("设置")
            .toolbar { ToolbarItem(placement: .topBarTrailing) { Button("完成") { showSettings = false } } }
        }
    }
}