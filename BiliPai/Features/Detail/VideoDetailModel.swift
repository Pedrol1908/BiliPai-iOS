import Foundation

@MainActor
final class VideoDetailModel: ObservableObject {
    @Published private(set) var detail: VideoDetail?
    @Published private(set) var related: [FeedItem] = []
    @Published private(set) var selectedCID: Int = 0
    @Published private(set) var loading = true
    @Published private(set) var errorMessage: String?

    private let api: BiliAPI
    init(api: BiliAPI) { self.api = api }

    func load(bvid: String) async {
        loading = true
        errorMessage = nil
        do {
            let info = try await api.detail(bvid: bvid)
            detail = info
            selectedCID = info.cid?.value ?? info.pages?.first?.cid?.value ?? 0
            related = (try? await api.recommend(index: 1)) ?? []
        } catch {
            errorMessage = error.localizedDescription
        }
        loading = false
    }

    func selectPage(_ page: VideoPage) {
        selectedCID = page.cid?.value ?? selectedCID
    }
}