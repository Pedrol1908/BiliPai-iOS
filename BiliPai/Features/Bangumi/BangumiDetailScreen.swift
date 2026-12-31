import SwiftUI
import UIKit

@MainActor
final class BangumiDetailModel: ObservableObject {
    @Published private(set) var detail: BangumiSeasonDetail?
    @Published private(set) var following = false
    @Published private(set) var loading = false
    @Published var feedback: String?
    @Published private(set) var reviews: [BangumiReviewItem] = []
    @Published private(set) var reviewCount: Int?
    @Published private(set) var reviewsLoading = false
    @Published private(set) var reviewsError: String?
    @Published private(set) var reviewHasMore = true
    @Published var reviewType = 0
    @Published var reviewSort = 0
    private var reviewCursor = ""
    private let api: BiliAPI
    private let vault: CredentialVault
    let seasonID: Int

    init(api: BiliAPI, vault: CredentialVault, seasonID: Int) {
        self.api = api
        self.vault = vault
        self.seasonID = seasonID
    }

    func load() async {
        loading = true
        do {
            let d = try await api.bangumiSeason(seasonID: seasonID)
            detail = d
            following = (d.isFollow?.value ?? 0) > 0
            await loadReviews(reset: true)
        } catch { feedback = error.localizedDescription }
        loading = false
    }

    /// 加载番剧点评（短评/长评、排序、游标分页）
    func loadReviews(reset: Bool = false) async {
        guard let mediaID = detail?.mediaId?.value, mediaID > 0 else { return }
        guard !reviewsLoading else { return }
        if reset { reviewCursor = ""; reviewHasMore = true }
        else if !reviewHasMore { return }
        reviewsLoading = true
        reviewsError = nil
        do {
            let page = try await api.bangumiReviews(
                mediaID: mediaID,
                type: reviewType == 1 ? "long" : "short",
                cursor: reset ? "" : reviewCursor,
                sort: reviewSort
            )
            if reset {
                reviews = page.items
                reviewCount = page.count ?? page.items.count
            } else {
                let existing = Set(reviews.map { $0.id })
                reviews.append(contentsOf: page.items.filter { !existing.contains($0.id) })
            }
            reviewCursor = page.next
            reviewHasMore = page.hasMore
        } catch {
            reviewsError = error.localizedDescription
        }
        reviewsLoading = false
    }

    func likeReview(_ review: BangumiReviewItem) async {
        guard let mediaID = detail?.mediaId?.value, let reviewID = review.reviewId?.value else { return }
        do {
            _ = try await api.likeBangumiReview(mediaID: mediaID, reviewID: reviewID)
            feedback = "已点赞点评"
        } catch { feedback = error.localizedDescription }
    }

    func dislikeReview(_ review: BangumiReviewItem) async {
        guard let mediaID = detail?.mediaId?.value, let reviewID = review.reviewId?.value else { return }
        do {
            _ = try await api.dislikeBangumiReview(mediaID: mediaID, reviewID: reviewID)
            feedback = "已踩点评"
        } catch { feedback = error.localizedDescription }
    }

    func deleteReview(_ review: BangumiReviewItem) async {
        guard let mediaID = detail?.mediaId?.value, let reviewID = review.reviewId?.value else { return }
        do {
            _ = try await api.deleteBangumiShortReview(mediaID: mediaID, reviewID: reviewID)
            reviews.removeAll { $0.id == review.id }
            feedback = "已删除短评"
        } catch { feedback = error.localizedDescription }
    }

    func toggleFollow() async {
        guard vault.isLoggedIn else { feedback = "请先登录"; return }
        do {
            _ = try await api.followBangumi(seasonID: seasonID, follow: !following)
            following.toggle()
            feedback = following ? "已追番" : "已取消追番"
        } catch { feedback = error.localizedDescription }
    }
}

struct BangumiDetailScreen: View {
    let seasonID: Int
    let api: BiliAPI
    let vault: CredentialVault
    @StateObject private var model: BangumiDetailModel
    @State private var selectedEpisode: BangumiEpisode?
    @State private var showComposer = false
    @State private var editingReview: BangumiReviewItem?
    @State private var showShareSheet = false
    @State private var showShareToMessage = false

    init(seasonID: Int, api: BiliAPI, vault: CredentialVault) {
        self.seasonID = seasonID
        self.api = api
        self.vault = vault
        _model = StateObject(wrappedValue: BangumiDetailModel(api: api, vault: vault, seasonID: seasonID))
    }

    var body: some View {
        ScrollView {
            if model.loading && model.detail == nil {
                ProgressView().padding(.top, 60)
            } else if let detail = model.detail {
                LazyVStack(alignment: .leading, spacing: 14) {
                    HStack(alignment: .top, spacing: 12) {
                        PosterImage(url: detail.cover, ratio: 3 / 4, cornerRadius: 12).frame(width: 110)
                        VStack(alignment: .leading, spacing: 8) {
                            Text(detail.title ?? "").font(.headline).lineLimit(3)
                            if let score = detail.rating?.score?.value, score > 0 {
                                PillTag(text: "\(score / 10) 分", tint: BiliPalette.rose)
                            }
                            Text(detail.evaluate ?? "").font(.caption).foregroundStyle(.secondary).lineLimit(4)
                            Button(model.following ? "已追番" : "追番") {
                                Task { await model.toggleFollow() }
                            }
                            .buttonStyle(.borderedProminent)
                            .tint(model.following ? .secondary : BiliPalette.rose)
                            if let feedback = model.feedback { Text(feedback).font(.caption2).foregroundStyle(BiliPalette.sky) }
                        }
                    }
                    if let stat = detail.stat {
                        HStack(spacing: 14) {
                            if let v = stat.views?.value { MetricText(symbol: "play", value: compactCount(v)) }
                            if let v = stat.danmakus?.value { MetricText(symbol: "bubble.left", value: compactCount(v)) }
                            if let v = stat.favorites?.value { MetricText(symbol: "star", value: compactCount(v)) }
                            if let v = stat.likes?.value { MetricText(symbol: "hand.thumbsup", value: compactCount(v)) }
                        }
                        .font(.caption)
                    }
                    if detail.seasonTitle != nil || detail.seasonTypeName != nil || !(detail.styles ?? []).isEmpty || !(detail.areas ?? []).isEmpty || detail.actors != nil || detail.staff != nil {
                        VStack(alignment: .leading, spacing: 6) {
                            if let st = detail.seasonTitle, !st.isEmpty { infoLine("系列", st) }
                            if let tn = detail.seasonTypeName, !tn.isEmpty { infoLine("类型", tn) }
                            if let styles = detail.styles, !styles.isEmpty { infoLine("风格", styles.joined(separator: " / ")) }
                            if let areas = detail.areas, !areas.isEmpty {
                                let names = areas.compactMap { $0.name }.filter { !$0.isEmpty }
                                if !names.isEmpty { infoLine("地区", names.joined(separator: " / ")) }
                            }
                            if let actors = detail.actors, !actors.isEmpty { infoLine("声优", actors) }
                            if let staff = detail.staff, !staff.isEmpty { infoLine("制作", staff) }
                        }
                        .padding(12)
                        .frame(maxWidth: .infinity, alignment: .leading)
                        .glassSurface(radius: 12)
                    }
                    if let seasons = detail.seasons, !seasons.isEmpty {
                        VStack(alignment: .leading, spacing: 8) {
                            Text("关联季度").font(.subheadline.weight(.bold))
                            ScrollView(.horizontal, showsIndicators: false) {
                                HStack(spacing: 10) {
                                    ForEach(seasons) { season in
                                        if season.id > 0 {
                                            NavigationLink {
                                                BangumiDetailScreen(seasonID: season.id, api: api, vault: vault)
                                            } label: {
                                                VStack(spacing: 4) {
                                                    PosterImage(url: season.cover, ratio: 3 / 4, cornerRadius: 8).frame(width: 76)
                                                    Text(season.displayTitle).font(.caption2.weight(.semibold)).lineLimit(1).frame(width: 76)
                                                }
                                            }
                                            .buttonStyle(.plain)
                                        }
                                    }
                                }
                            }
                        }
                    }
                    if let episodes = detail.episodes, !episodes.isEmpty {
                        Text("选集 · \(episodes.count)").font(.subheadline.weight(.bold))
                        LazyVGrid(columns: [GridItem(.adaptive(minimum: 70), spacing: 8)], spacing: 8) {
                            ForEach(episodes) { ep in
                                Button {
                                    if let cid = ep.cid?.value, cid > 0 {
                                        selectedEpisode = ep
                                    } else {
                                        model.feedback = "该集暂无可播放的 CID"
                                    }
                                } label: {
                                    VStack(spacing: 2) {
                                        Text(ep.title ?? "P\(ep.id)").font(.caption)
                                        if let badge = ep.badge, !badge.isEmpty {
                                            Text(badge).font(.caption2).foregroundStyle(BiliPalette.rose)
                                        }
                                    }
                                    .padding(.vertical, 8)
                                    .frame(maxWidth: .infinity)
                                    .background(.ultraThinMaterial, in: RoundedRectangle(cornerRadius: 8))
                                }
                                .buttonStyle(.plain)
                            }
                        }
                    }
                    reviewsSection
                }
                .padding(14)
            } else {
                FeedStateView(message: model.feedback ?? "加载失败") { Task { await model.load() } }
            }
        }
        .navigationTitle("番剧详情")
        .navigationBarTitleDisplayMode(.inline)
        .toolbar {
            ToolbarItem(placement: .topBarTrailing) {
                Menu {
                    Button { showShareSheet = true } label: { Label("系统分享", systemImage: "square.and.arrow.up") }
                    Button { showShareToMessage = true } label: { Label("分享到私信", systemImage: "paperplane") }
                    Button {
                        UIPasteboard.general.string = shareLink
                        model.feedback = "已复制番剧链接"
                    } label: {
                        Label("复制链接", systemImage: "link")
                    }
                } label: {
                    Image(systemName: "square.and.arrow.up")
                }
            }
        }
        .task { await model.load() }
        .sheet(isPresented: $showShareSheet) {
            ShareSheet(items: [shareContent])
        }
        .sheet(isPresented: $showShareToMessage) {
            TextShareToMessageSheet(api: api, vault: vault, title: "分享番剧", content: shareContent)
        }
        .sheet(isPresented: $showComposer) {
            if let mediaID = model.detail?.mediaId?.value, mediaID > 0 {
                BangumiReviewComposerSheet(api: api, mediaID: mediaID, existing: editingReview) {
                    Task { await model.loadReviews(reset: true) }
                }
            }
        }
        .fullScreenCover(item: $selectedEpisode) { ep in
            VideoPlayerScreen(
                bvid: ep.bvid ?? "",
                cid: ep.cid?.value ?? 0,
                aid: ep.aid?.value ?? 0,
                title: "\(model.detail?.title ?? "") \(ep.displayTitle)",
                api: api,
                vault: vault,
                upName: model.detail?.title ?? "",
                coverURL: ep.cover ?? model.detail?.cover,
                epID: ep.epId?.value ?? 0
            )
        }
    }

    private var shareLink: String { "https://www.bilibili.com/bangumi/play/ss\(seasonID)" }

    private var shareContent: String { "\(model.detail?.title ?? "番剧")\n\(shareLink)" }

    private func infoLine(_ title: String, _ value: String) -> some View {
        HStack(alignment: .top, spacing: 8) {
            Text(title).font(.caption2).foregroundStyle(.secondary).frame(width: 34, alignment: .leading)
            Text(value).font(.caption2).foregroundStyle(.primary).lineLimit(3)
        }
    }

    @ViewBuilder
    private var reviewsSection: some View {
        VStack(alignment: .leading, spacing: 10) {
            HStack {
                Text("用户点评").font(.subheadline.weight(.bold))
                if let count = model.reviewCount, count > 0 {
                    Text("(\(count))").font(.caption).foregroundStyle(.secondary)
                }
                Spacer()
                Button {
                    editingReview = nil
                    showComposer = true
                } label: {
                    Label("写短评", systemImage: "square.and.pencil")
                        .font(.caption.weight(.semibold))
                }
                .buttonStyle(.plain)
                .foregroundStyle(BiliPalette.rose)
            }
            HStack(spacing: 8) {
                reviewChip("短评", selected: model.reviewType == 0) {
                    model.reviewType = 0
                    Task { await model.loadReviews(reset: true) }
                }
                reviewChip("长评", selected: model.reviewType == 1) {
                    model.reviewType = 1
                    Task { await model.loadReviews(reset: true) }
                }
                Spacer()
                Menu {
                    Button("最新") { model.reviewSort = 0; Task { await model.loadReviews(reset: true) } }
                    Button("最热") { model.reviewSort = 1; Task { await model.loadReviews(reset: true) } }
                } label: {
                    Text(model.reviewSort == 0 ? "最新" : "最热").font(.caption.weight(.semibold))
                }
            }
            if model.reviewsLoading && model.reviews.isEmpty {
                ProgressView().tint(BiliPalette.rose).padding(.top, 16)
            } else if let error = model.reviewsError, model.reviews.isEmpty {
                FeedStateView(message: error) { Task { await model.loadReviews(reset: true) } }
            } else if model.reviews.isEmpty {
                Text("暂无点评").font(.footnote).foregroundStyle(.secondary)
            } else {
                ForEach(model.reviews) { review in
                    reviewCard(review)
                }
                if model.reviewsLoading {
                    ProgressView().tint(BiliPalette.rose).padding(.vertical, 6)
                } else if model.reviewHasMore {
                    Button("加载更多") { Task { await model.loadReviews() } }
                        .font(.caption.weight(.semibold))
                        .foregroundStyle(BiliPalette.rose)
                }
            }
        }
    }

    private func reviewChip(_ title: String, selected: Bool, action: @escaping () -> Void) -> some View {
        Button(action: action) {
            Text(title).font(.caption.weight(.semibold))
                .foregroundStyle(selected ? .white : .primary)
                .padding(.horizontal, 12).padding(.vertical, 6)
                .background {
                    if selected { Capsule().fill(BiliPalette.rose) }
                    else { Capsule().fill(.ultraThinMaterial) }
                }
        }
        .buttonStyle(.plain)
    }

    private func reviewCard(_ review: BangumiReviewItem) -> some View {
        VStack(alignment: .leading, spacing: 8) {
            HStack(spacing: 8) {
                PosterImage(url: review.author?.avatar, ratio: 1, cornerRadius: 16).frame(width: 32, height: 32)
                VStack(alignment: .leading, spacing: 2) {
                    Text(review.author?.uname ?? "用户").font(.caption.weight(.semibold))
                    Text(review.pushTimeStr ?? "").font(.caption2).foregroundStyle(.secondary)
                }
                Spacer()
                if let score = review.score?.value, score > 0 {
                    Text("\(score) 分").font(.caption.weight(.bold)).foregroundStyle(BiliPalette.rose)
                }
                if model.reviewType == 0, review.author?.mid?.value == vault.profile?.mid {
                    Menu {
                        Button { editingReview = review; showComposer = true } label: { Label("编辑", systemImage: "pencil") }
                        Button(role: .destructive) { Task { await model.deleteReview(review) } } label: { Label("删除", systemImage: "trash") }
                    } label: {
                        Image(systemName: "ellipsis").font(.caption).foregroundStyle(.secondary)
                    }
                }
            }
            if let title = review.title, !title.isEmpty {
                Text(title).font(.subheadline.weight(.semibold)).lineLimit(2)
            }
            if let content = review.content, !content.isEmpty {
                Text(content).font(.footnote).lineSpacing(3).lineLimit(6)
            }
            HStack(spacing: 16) {
                Button { Task { await model.likeReview(review) } } label: {
                    Label("\(review.stat?.likes?.value ?? 0)", systemImage: "hand.thumbsup")
                        .font(.caption2).foregroundStyle(.secondary)
                }
                .buttonStyle(.plain)
                Button { Task { await model.dislikeReview(review) } } label: {
                    Label("\(review.stat?.disliked?.value ?? 0)", systemImage: "thumbsdown")
                        .font(.caption2).foregroundStyle(.secondary)
                }
                .buttonStyle(.plain)
                Spacer()
            }
        }
        .padding(12)
        .frame(maxWidth: .infinity, alignment: .leading)
        .glassSurface(radius: 14)
    }
}