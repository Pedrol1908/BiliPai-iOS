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

    private func load() async {
        do { detail = try await api.article(id: articleID) }
        catch { self.error = error.localizedDescription }
    }
}