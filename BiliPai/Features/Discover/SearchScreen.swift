import SwiftUI

@MainActor
final class SearchModel: ObservableObject {
    @Published var keyword = ""
    @Published private(set) var results: [FeedItem] = []
    @Published private(set) var loading = false
    @Published private(set) var errorMessage: String?
    @Published private(set) var history: [String] = []
    private let api: BiliAPI
    private let historyKey = "bilipai.search.history"

    init(api: BiliAPI) {
        self.api = api
        history = UserDefaults.standard.stringArray(forKey: historyKey) ?? []
    }

    func submit(_ text: String? = nil) async {
        let q = (text ?? keyword).trimmingCharacters(in: .whitespacesAndNewlines)
        guard !q.isEmpty else { return }
        keyword = q
        loading = true
        errorMessage = nil
        history = ([q] + history.filter { $0 != q }).prefix(8).map { $0 }
        UserDefaults.standard.set(history, forKey: historyKey)
        do {
            results = try await api.search(keyword: q)
        } catch {
            errorMessage = error.localizedDescription
        }
        loading = false
    }

    func clearHistory() {
        history = []
        UserDefaults.standard.removeObject(forKey: historyKey)
    }
}

struct SearchScreen: View {
    let api: BiliAPI
    let vault: CredentialVault
    @StateObject private var model: SearchModel

    init(api: BiliAPI, vault: CredentialVault) {
        self.api = api
        self.vault = vault
        _model = StateObject(wrappedValue: SearchModel(api: api))
    }

    var body: some View {
        NavigationStack {
            ScrollView {
                LazyVStack(spacing: 16) {
                    if model.results.isEmpty && !model.loading {
                        searchHistory
                    }
                    if let error = model.errorMessage {
                        FeedStateView(message: error) { Task { await model.submit() } }
                    } else {
                        LazyVGrid(columns: [GridItem(.adaptive(minimum: 155), spacing: 12)], spacing: 16) {
                            ForEach(model.results) { item in
                                NavigationLink(value: item.bvid ?? "") { VideoCard(item: item) }
                                    .buttonStyle(.plain)
                            }
                        }
                    }
                }
                .padding(14)
            }
            .navigationTitle("搜索")
            .searchable(text: $model.keyword, prompt: "视频、UP主、番剧")
            .onSubmit(of: .search) { Task { await model.submit() } }
            .overlay {
                if model.loading { ProgressView().tint(BiliPalette.rose) }
            }
            .navigationDestination(for: String.self) { bvid in
                VideoDetailView(bvid: bvid, api: api, vault: vault)
            }
        }
    }

    private var searchHistory: some View {
        VStack(alignment: .leading, spacing: 10) {
            HStack {
                Text("搜索历史").font(.subheadline.weight(.semibold))
                Spacer()
                Button("清空") { model.clearHistory() }.font(.caption).foregroundStyle(.secondary)
            }
            if model.history.isEmpty {
                Text("输入关键词，使用 wbi 签名搜索 B 站视频")
                    .font(.footnote).foregroundStyle(.secondary)
            } else {
                FlowChips(items: model.history) { term in
                    Task { await model.submit(term) }
                }
            }
        }
        .padding(.top, 20)
    }
}

struct FlowChips: View {
    let items: [String]
    let onTap: (String) -> Void
    var body: some View {
        LazyVGrid(columns: [GridItem(.adaptive(minimum: 85), spacing: 8)], spacing: 8) {
            ForEach(items, id: \.self) { item in
                Button { onTap(item) } label: {
                    Text(item).font(.caption).lineLimit(1)
                        .padding(.horizontal, 10).padding(.vertical, 7)
                        .background(.ultraThinMaterial, in: Capsule())
                }
                .buttonStyle(.plain)
            }
        }
    }
}