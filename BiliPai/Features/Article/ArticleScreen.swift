import SwiftUI

struct ArticleScreen: View {
    let articleID: Int
    let api: BiliAPI
    @State private var detail: ArticleDetail?
    @State private var error: String?

    var body: some View {
        ScrollView {
            if let detail {
                VStack(alignment: .leading, spacing: 14) {
                    Text(detail.title ?? "专栏").font(.title3.weight(.bold))
                    if let author = detail.author?.name {
                        Text(author).font(.caption).foregroundStyle(.secondary)
                    }
                    if let collection = detail.list, let articles = collection.articles, !articles.isEmpty {
                        collectionBar(collection: collection, articles: articles)
                    }
                    Text(HTMLText.plain(detail.content ?? detail.summary ?? ""))
                        .font(.footnote)
                        .foregroundStyle(.primary)
                        .lineSpacing(6)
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
        .task { await load() }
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