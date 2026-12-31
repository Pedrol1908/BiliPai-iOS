import SwiftUI
import UIKit

struct ArticleScreen: View {
    let articleID: Int
    let api: BiliAPI
    @State private var detail: ArticleDetail?
    @State private var error: String?
    @State private var liked = false
    @State private var favorited = false
    @State private var actionHint: String?
    @State private var showShare = false
    @State private var showSystemShare = false
    @State private var showDynamicComposer = false
    @AppStorage("bilipai.article.fontScale") private var articleFontScale = 1.0

    var body: some View {
        ScrollView {
            if let detail {
                VStack(alignment: .leading, spacing: 14) {
                    Text(detail.title ?? "专栏").font(.title3.weight(.bold))
                    if let author = detail.author?.name {
                        Text(author).font(.caption).foregroundStyle(.secondary)
                    }
                    actionBar
                    if let collection = detail.list, let articles = collection.articles, !articles.isEmpty {
                        collectionBar(collection: collection, articles: articles)
                    }
                    Text(HTMLText.plain(detail.content ?? detail.summary ?? ""))
                        .font(.system(size: CGFloat(14 * articleFontScale)))
                        .foregroundStyle(.primary)
                        .lineSpacing(6)
                    Divider()
                    CommentSection(api: api, vault: api.vault, aid: articleID, type: 12, contextTitle: detail.title ?? "")
                }
                .padding(16)
            } else if let error {
                FeedStateView(message: error) { Task { await load() } }
            } else {
                ProgressView().padding(.top, 60)
            }
        }
        .navigationTitle("专栏")
        .navigationBarTitleDisplayMode(.inline)
        .toolbar {
            ToolbarItemGroup(placement: .topBarTrailing) {
                Menu {
                    ForEach([(0.9, "小"), (1.0, "标准"), (1.15, "大"), (1.3, "超大")], id: \.0) { item in
                        Button {
                            articleFontScale = item.0
                        } label: {
                            if abs(articleFontScale - item.0) < 0.01 {
                                Label(item.1, systemImage: "checkmark")
                            } else {
                                Text(item.1)
                            }
                        }
                    }
                } label: {
                    Image(systemName: "textformat.size")
                }
                Menu {
                    Button { showSystemShare = true } label: { Label("系统分享", systemImage: "square.and.arrow.up") }
                    Button { showShare = true } label: { Label("分享到私信", systemImage: "paperplane") }
                    Button { showDynamicComposer = true } label: { Label("分享到动态", systemImage: "square.and.pencil") }
                    Button {
                        UIPasteboard.general.string = shareContent
                        actionHint = "已复制专栏链接"
                    } label: {
                        Label("复制链接", systemImage: "link")
                    }
                } label: {
                    Image(systemName: "square.and.arrow.up")
                }
            }
        }
        .sheet(isPresented: $showShare) {
            TextShareToMessageSheet(
                api: api,
                vault: api.vault,
                title: "分享专栏",
                content: shareContent
            )
        }
        .sheet(isPresented: $showSystemShare) {
            ShareSheet(items: [shareContent])
        }
        .sheet(isPresented: $showDynamicComposer) {
            DynamicComposerSheet(api: api, vault: api.vault, initialText: shareContent) { }
        }
        .task { await load() }
    }

    private var shareContent: String {
        "\(detail?.title ?? "B站专栏")\nhttps://www.bilibili.com/read/cv\(articleID)"
    }

    private var actionBar: some View {
        HStack(spacing: 12) {
            Button {
                Task { await toggleLike() }
            } label: {
                Label(liked ? "已点赞" : "点赞", systemImage: liked ? "hand.thumbsup.fill" : "hand.thumbsup")
                    .font(.caption.weight(.semibold))
            }
            .buttonStyle(.bordered)
            .tint(liked ? BiliPalette.rose : .secondary)
            Button {
                Task { await toggleFavorite() }
            } label: {
                Label(favorited ? "已收藏" : "收藏", systemImage: favorited ? "star.fill" : "star")
                    .font(.caption.weight(.semibold))
            }
            .buttonStyle(.bordered)
            .tint(favorited ? BiliPalette.rose : .secondary)
            if let actionHint {
                Text(actionHint).font(.caption2).foregroundStyle(.secondary)
            }
            Spacer()
        }
    }

    private func toggleLike() async {
        guard api.vault.isLoggedIn else { actionHint = "请先登录"; return }
        do {
            _ = try await api.setArticleLike(id: articleID, like: !liked)
            liked.toggle()
            actionHint = liked ? "已点赞" : "已取消点赞"
        } catch { actionHint = error.localizedDescription }
    }

    private func toggleFavorite() async {
        guard api.vault.isLoggedIn else { actionHint = "请先登录"; return }
        do {
            _ = try await api.setArticleFavorite(id: articleID, favorite: !favorited)
            favorited.toggle()
            actionHint = favorited ? "已收藏" : "已取消收藏"
        } catch { actionHint = error.localizedDescription }
    }

    /// 合集导航（适配上游 ArticleCollectionNavigation：上一篇/下一篇）
    @ViewBuilder
    private func collectionBar(collection: ArticleCollection, articles: [ArticleCollectionItem]) -> some View {
        let index = articles.firstIndex(where: { $0.id?.value == articleID }) ?? 0
        VStack(alignment: .leading, spacing: 8) {
            HStack(spacing: 6) {
                Image(systemName: "books.vertical.fill").foregroundStyle(BiliPalette.rose)
                Text(collection.name ?? "合集").font(.caption.weight(.semibold))
                Spacer()
                Text("\(index + 1)/\(articles.count)").font(.caption2).foregroundStyle(.secondary)
            }
            HStack(spacing: 10) {
                if index > 0, let prev = articles[index - 1].id?.value {
                    NavigationLink {
                        ArticleScreen(articleID: prev, api: api)
                    } label: {
                        Label("上一篇", systemImage: "chevron.left").font(.caption.weight(.semibold))
                    }
                    .buttonStyle(.bordered)
                }
                if index + 1 < articles.count, let next = articles[index + 1].id?.value {
                    NavigationLink {
                        ArticleScreen(articleID: next, api: api)
                    } label: {
                        Label("下一篇", systemImage: "chevron.right").font(.caption.weight(.semibold))
                    }
                    .buttonStyle(.bordered)
                }
            }
        }
        .padding(12)
        .frame(maxWidth: .infinity, alignment: .leading)
        .glassSurface(radius: 14)
    }

    private func load() async {
        do { detail = try await api.article(id: articleID) }
        catch { self.error = error.localizedDescription }
    }
}