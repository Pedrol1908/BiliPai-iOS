import SwiftUI

@main
struct BiliPaiApp: App {
    @StateObject private var vault: CredentialVault
    @StateObject private var api: BiliAPI

    init() {
        let createdVault = CredentialVault()
        let createdAPI = BiliAPI(vault: createdVault)
        _vault = StateObject(wrappedValue: createdVault)
        _api = StateObject(wrappedValue: createdAPI)
        DownloadManager.shared = DownloadManager(api: createdAPI)
    }

    var body: some Scene {
        WindowGroup {
            RootTabView(api: api, vault: vault)
                .tint(BiliPalette.rose)
                .task { await api.bootstrap() }
        }
    }
}

struct RootTabView: View {
    let api: BiliAPI
    let vault: CredentialVault
    @ObservedObject private var appearance = AppearanceSettings.shared
    @State private var selection = 0

    var body: some View {
        TabView(selection: $selection) {
            HomeFeedView(api: api, vault: vault)
                .tabItem { Label("首页", systemImage: "house.fill") }
                .tag(0)
            LiveScreen(api: api, vault: vault)
                .tabItem { Label("直播", systemImage: "antenna.radiowaves.left.and.right") }
                .tag(1)
            BangumiScreen(api: api, vault: vault)
                .tabItem { Label("番剧", systemImage: "tv.fill") }
                .tag(2)
            DynamicScreen(api: api, vault: vault)
                .tabItem { Label("动态", systemImage: "bolt.horizontal.fill") }
                .tag(3)
            ProfileScreen(api: api, vault: vault)
                .tabItem { Label("我的", systemImage: "person.crop.circle.fill") }
                .tag(4)
        }
        .toolbarBackground(.ultraThinMaterial, for: .tabBar)
        .preferredColorScheme(appearance.preferredColorScheme)
    }
}