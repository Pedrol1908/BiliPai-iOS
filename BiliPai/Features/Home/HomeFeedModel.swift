import Foundation

enum HomeChannel: String, CaseIterable, Identifiable {
    case recommend = "推荐"
    case popular = "热门"
    case ranking = "排行"
    var id: String { rawValue }
}

@MainActor
final class HomeFeedModel: ObservableObject {
    @Published var channel: HomeChannel = .recommend
    @Published private(set) var items: [FeedItem] = []
    @Published private(set) var loading = false
    @Published private(set) var errorMessage: String?
    @Published private(set) var exhausted = false

    private let api: BiliAPI
    private var page = 1
    private var freshIndex = 1

    init(api: BiliAPI) { self.api = api }

    func select(_ channel: HomeChannel) async {
        guard channel != self.channel else { return }
        self.channel = channel
        await reload()
    }

    func reload() async {
        page = 1
        freshIndex = 1
        exhausted = false
        errorMessage = nil
        loading = true
        do {
            items = AppearanceSettings.shared.filterStore.apply(to: try await fetch(page: 1))
        } catch {
            errorMessage = error.localizedDescription
        }
        loading = false
    }

    /// 首页「换一换」：递增 fresh_idx 拉取新一批推荐
    func shuffle() async {
        guard channel == .recommend, !loading else { return }
        loading = true
        freshIndex += 1
        exhausted = false
        errorMessage = nil
        do {
            items = AppearanceSettings.shared.filterStore.apply(to: try await fetch(page: 1))
        } catch {
            errorMessage = error.localizedDescription
        }
        loading = false
    }

    func loadMore() async {
        guard !loading, !exhausted, !items.isEmpty else { return }
        loading = true
        page += 1
        freshIndex += 1
        do {
            let more = AppearanceSettings.shared.filterStore.apply(to: try await fetch(page: page))
            if more.isEmpty { exhausted = true }
            else { appendUnique(more) }
        } catch {
            errorMessage = error.localizedDescription
        }
        loading = false
    }

    private func fetch(page: Int) async throws -> [FeedItem] {
        switch channel {
        case .recommend: return try await api.recommend(index: freshIndex)
        case .popular: return try await api.popular(page: page)
        case .ranking: return page == 1 ? (try await api.ranking()) : []
        }
    }

    private func appendUnique(_ newItems: [FeedItem]) {
        var seen = Set(items.compactMap { $0.bvid })
        for item in newItems {
            guard let bvid = item.bvid else { continue }
            if seen.insert(bvid).inserted { items.append(item) }
        }
    }
}