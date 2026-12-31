import SwiftUI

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
            following = (d.is_follow?.value ?? 0) > 0
            await loadReviews(reset: true)
        } catch { feedback = error.localizedDescription }
        loading = false
    }

    /// 加载番剧点评（短评/长评、排序、游标分页）
    func loadReviews(reset: Bool = false) async {
        guard let mediaID = detail?.media_id?.value, mediaID > 0 else { return }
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
        guard let mediaID = detail?.media_id?.value, let reviewID = review.reviewId?.value else { return }
        do {
            _ = try await api.likeBangumiReview(mediaID: mediaID, reviewID: reviewID)
            feedback = "已点赞点评"
        } catch { feedback = error.localizedDescription }
    }

    func dislikeReview(_ review: BangumiReviewItem) async {
        guard let mediaID = detail?.media_id?.value, let reviewID = review.reviewId?.value else { return }
        do {
            _ = try await api.dislikeBangumiReview(mediaID: mediaID, reviewID: reviewID)
            feedback = "已踩点评"
        } catch { feedback = error.localizedDescription }
    }

    func deleteReview(_ review: BangumiReviewItem) async {
        guard let mediaID = detail?.media_id?.value, let reviewID = review.reviewId?.value else { return }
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
        .task { await model.load() }
        .sheet(isPresented: $showComposer) {
            if let mediaID = model.detail?.media_id?.value, mediaID > 0 {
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
                epID: ep.ep_id?.value ?? 0
            )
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