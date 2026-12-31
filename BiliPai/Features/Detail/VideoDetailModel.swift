import Foundation

@MainActor
final class VideoDetailModel: ObservableObject {
    @Published private(set) var detail: VideoDetail?
    @Published private(set) var related: [FeedItem] = []
    @Published private(set) var folders: [FavoriteFolder] = []
    @Published private(set) var bgmList: [BgmInfo] = []
    @Published private(set) var tags: [VideoTag] = []
    @Published var inWatchLater = false
    @Published private(set) var selectedCID: Int = 0
    @Published private(set) var loading = true
    @Published private(set) var errorMessage: String?

    private let api: BiliAPI
    private let vault: CredentialVault
    init(api: BiliAPI, vault: CredentialVault) { self.api = api; self.vault = vault }

    func load(bvid: String) async {
        loading = true
        errorMessage = nil
        do {
            let info = try await api.detail(bvid: bvid)
            detail = info
            selectedCID = info.cid?.value ?? info.pages?.first?.cid?.value ?? 0
            related = (try? await api.recommend(index: 1)) ?? []
            if let aid = info.aid?.value, let cid = info.cid?.value, aid > 0, cid > 0 {
                bgmList = (try? await api.bgmList(aid: aid, cid: cid)) ?? []
            }
            tags = (try? await api.videoTags(bvid: bvid, cid: info.cid?.value ?? 0)) ?? []
            if vault.isLoggedIn, let mid = vault.profile?.mid {
                folders = (try? await api.favorites(uid: mid)) ?? []
            }
            if vault.isLoggedIn {
                let list = (try? await api.watchLaterList()) ?? []
                inWatchLater = list.contains { $0.bvid == bvid }
            } else {
                inWatchLater = false
            }
        } catch {
            errorMessage = error.localizedDescription
        }
        loading = false
    }

    /// 重新加载收藏夹列表（新建收藏夹后刷新）
    func reloadFolders() async {
        guard vault.isLoggedIn, let mid = vault.profile?.mid else { return }
        folders = (try? await api.favorites(uid: mid)) ?? []
    }

    func selectPage(_ page: VideoPage) {
        selectedCID = page.cid?.value ?? selectedCID
    }
}