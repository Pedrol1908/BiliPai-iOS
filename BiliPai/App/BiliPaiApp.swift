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
    @ObservedObject private var tabBar = TabBarSettings.shared
    @ObservedObject private var privacyLock = PrivacyLockManager.shared
    @Environment(\.scenePhase) private var scenePhase
    @State private var selection = 0
    @State private var themeClock = Date()

    var body: some View {
        TabView(selection: $selection) {
            ForEach(TabBarSettings.allTabs.filter { tabBar.isVisible($0.id) }) { tab in
                tabContent(tab.id)
                    .tabItem { Label(tab.title, systemImage: tab.icon) }
                    .tag(tab.id)
            }
        }
        .toolbarBackground(.ultraThinMaterial, for: .tabBar)
        .dynamicTypeSize(appearance.dynamicTypeSize)
        .preferredColorScheme(appearance.preferredColorScheme(at: themeClock))
        .onChange(of: tabBar.hiddenTabs) { _, _ in
            if !tabBar.isVisible(selection), let first = TabBarSettings.allTabs.first(where: { tabBar.isVisible($0.id) }) {
                selection = first.id
            }
        }
        .onReceive(Timer.publish(every: 60, on: .main, in: .common).autoconnect()) { date in
            themeClock = date
        }
        .overlay {
            if privacyLock.enabled && !privacyLock.unlocked {
                PrivacyLockView()
            }
        }
        .onChange(of: scenePhase) { _, phase in
            if phase == .background { privacyLock.lock() }
        }
    }

    @ViewBuilder
    private func tabContent(_ id: Int) -> some View {
        switch id {
        case 0: HomeFeedView(api: api, vault: vault)
        case 1: LiveScreen(api: api, vault: vault)
        case 2: BangumiScreen(api: api, vault: vault)
        case 3: DynamicScreen(api: api, vault: vault)
        default: ProfileScreen(api: api, vault: vault)
        }
    }
}