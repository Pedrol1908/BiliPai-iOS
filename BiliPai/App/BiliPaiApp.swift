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
            UserAgreementGate {
                RootTabView(api: api, vault: vault)
                    .tint(BiliPalette.rose)
                    .task { await api.bootstrap() }
            }
        }
    }
}

private enum AppRoute: Identifiable {
    case search(String)
    case video(String)
    case watchLater

    var id: String {
        switch self {
        case .search: return "search"
        case .video(let bvid): return "video-\(bvid)"
        case .watchLater: return "watchlater"
        }
    }
}

struct RootTabView: View {
    let api: BiliAPI
    let vault: CredentialVault
    @ObservedObject private var appearance = AppearanceSettings.shared
    @ObservedObject private var tabBar = TabBarSettings.shared
    @ObservedObject private var privacyLock = PrivacyLockManager.shared
    @ObservedObject private var router = DeepLinkRouter.shared
    @Environment(\.scenePhase) private var scenePhase
    @State private var selection = 0
    @State private var themeClock = Date()
    @State private var presentedRoute: AppRoute?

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
        .onAppear { consumePendingRoutes() }
        .onChange(of: router.selectedTab) { _, _ in consumePendingRoutes() }
        .onChange(of: router.searchKeyword) { _, _ in consumePendingRoutes() }
        .onChange(of: router.openBVID) { _, _ in consumePendingRoutes() }
        .onChange(of: router.showWatchLater) { _, _ in consumePendingRoutes() }
        .sheet(item: $presentedRoute) { route in
            switch route {
            case .search(let keyword):
                SearchScreen(api: api, vault: vault, initialKeyword: keyword)
            case .video(let bvid):
                NavigationStack {
                    VideoDetailView(bvid: bvid, api: api, vault: vault)
                }
            case .watchLater:
                NavigationStack {
                    WatchLaterScreen(api: api, vault: vault)
                }
            }
        }
    }

    private func consumePendingRoutes() {
        if let tab = router.selectedTab {
            if TabBarSettings.allTabs.contains(where: { $0.id == tab }) { selection = tab }
            router.selectedTab = nil
        }
        if let keyword = router.searchKeyword {
            presentedRoute = .search(keyword)
            router.searchKeyword = nil
        }
        if let bvid = router.openBVID, !bvid.isEmpty {
            presentedRoute = .video(bvid)
            router.openBVID = nil
        }
        if router.showWatchLater {
            presentedRoute = .watchLater
            router.showWatchLater = false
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