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
    @Published private(set) var rankingRid = 0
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

    /// 切换排行榜分区（上游 ranking/v2 rid）
    func selectRanking(rid: Int) async {
        guard channel == .ranking, rid != rankingRid else { return }
        rankingRid = rid
        await reload()
    }

    func reload() async {
        page = 1
        freshIndex = HomeFeedVideoSourcePolicy.resolveRecommendFeedRequestIndex(isLoadMore: false, isManualRefresh: false, currentRefreshIndex: freshIndex)
        exhausted = false
        errorMessage = nil
        loading = true
        do {
            items = applyFilters(try await fetch(page: 1))
        } catch {
            errorMessage = error.localizedDescription
        }
        loading = false
    }

    /// 首页「换一换」：递增 fresh_idx 拉取新一批推荐
    func shuffle() async {
        guard channel == .recommend, !loading else { return }
        loading = true
        freshIndex = HomeFeedVideoSourcePolicy.resolveRecommendFeedRequestIndex(isLoadMore: false, isManualRefresh: true, currentRefreshIndex: freshIndex)
        exhausted = false
        errorMessage = nil
        do {
            items = applyFilters(try await fetch(page: 1))
        } catch {
            errorMessage = error.localizedDescription
        }
        loading = false
    }

    func loadMore() async {
        guard !loading, !exhausted, !items.isEmpty, shouldContinueHomeViewModelSpecFeedLoading(currentCount: items.count) else { return }
        loading = true
        page += 1
        freshIndex = HomeFeedVideoSourcePolicy.resolveRecommendFeedRequestIndex(isLoadMore: true, isManualRefresh: false, currentRefreshIndex: freshIndex)
        do {
            let more = applyFilters(try await fetch(page: page))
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
        case .ranking: return page == 1 ? (try await api.ranking(rid: rankingRid)) : []
        }
    }

    /// 应用信息流过滤规则与本地「不感兴趣」隐藏，并记录被过滤内容
    private func applyFilters(_ items: [FeedItem]) -> [FeedItem] {
        let kept = AppearanceSettings.shared.filterStore.apply(to: items).filter { !FeedDismissStore.shared.isHidden($0.bvid) && !BlockedUpStore.shared.isBlocked($0.owner?.mid?.value) }
        let keptIDs = Set(kept.map { $0.id })
        for item in items where !keptIDs.contains(item.id) {
            let reason: String
            var matchedKeyword: String? = nil
            if FeedDismissStore.shared.isHidden(item.bvid) {
                reason = "不感兴趣"
            } else if BlockedUpStore.shared.isBlocked(item.owner?.mid?.value) {
                reason = "UP 主黑名单"
            } else if let rule = AppearanceSettings.shared.filterStore.rules.first(where: { $0.enabled && $0.matches(item) }) {
                reason = "规则：\(rule.name)"
                let title = item.title ?? ""
                let desc = item.desc ?? ""
                matchedKeyword = rule.keywords.first { !$0.isEmpty && (title.localizedCaseInsensitiveContains($0) || desc.localizedCaseInsensitiveContains($0)) }
            } else {
                reason = "JS 过滤器"
            }
            FilterHistoryStore.shared.record(kind: "视频", reason: reason, text: item.title ?? "", author: item.owner?.name ?? "", authorMid: item.owner?.mid?.value, keyword: matchedKeyword)
        }
        return kept
    }

    /// 首页卡片「不感兴趣」：本地隐藏并持久化
    func dismiss(_ item: FeedItem) {
        let feedbackVideo = HomeNotInterestedVideo(
            bvid: item.bvid ?? "",
            title: item.title ?? "",
            tname: "",
            ownerMid: Int64(item.owner?.mid?.value ?? 0),
            ownerName: item.owner?.name ?? "",
            ownerFace: item.owner?.face ?? ""
        )
        let reasons = HomeNotInterestedPolicy.resolveHomeNotInterestedReasons(video: feedbackVideo)
        let action = HomeNotInterestedPolicy.resolveHomeNotInterestedAction(video: feedbackVideo, reason: HomeNotInterestedPolicy.resolveDefaultHomeNotInterestedReason())
        if let bvid = item.bvid { FeedDismissStore.shared.hide(bvid) }
        FilterHistoryStore.shared.record(kind: "视频", reason: reasons.first?.name ?? "不感兴趣", text: item.title ?? "", author: item.owner?.name ?? "", authorMid: item.owner?.mid?.value, keyword: action.keywords.first)
        items.removeAll { $0.id == item.id }
    }

    private func appendUnique(_ newItems: [FeedItem]) {
        var seen = Set(items.compactMap { $0.bvid })
        for item in newItems {
            guard let bvid = item.bvid else { continue }
            if seen.insert(bvid).inserted { items.append(item) }
        }
        if items.count >= HOME_VIEW_MODEL_SPEC_FEED_MAX_CARDS {
            items = Array(items.prefix(HOME_VIEW_MODEL_SPEC_FEED_MAX_CARDS))
            exhausted = true
        }
    }
}