import SwiftUI

@MainActor
final class StoryModel: ObservableObject {
    @Published private(set) var items: [FeedItem] = []
    @Published private(set) var loading = false
    @Published private(set) var errorMessage: String?
    private let api: BiliAPI
    private var rawItems: [StoryFeedItem] = []
    private(set) var continuationAid: Int64 = 0
    init(api: BiliAPI) { self.api = api }

    func load() async {
        loading = true
        errorMessage = nil
        do {
            let fetched = try await api.storyFeedItems()
            rawItems = StoryFeedPolicy.mergeStoryFeedItems(existingItems: [], newItems: fetched)
            items = rawItems.map { $0.toFeedItem() }
            continuationAid = StoryFeedPolicy.resolveNextStoryFeedAid(previousAid: 0, items: rawItems)
        }
        catch { errorMessage = error.localizedDescription }
        loading = false
    }
}

/// 竖屏故事流（适配上游 feature/story）：全屏分页，上下滑动切换推荐视频，点按播放完整视频
struct StoryFeedView: View {
    let api: BiliAPI
    let vault: CredentialVault
    @StateObject private var model: StoryModel
    @State private var currentID: String?
    @State private var playing: FeedItem?
    @Environment(\.dismiss) private var dismiss

    init(api: BiliAPI, vault: CredentialVault) {
        self.api = api
        self.vault = vault
        _model = StateObject(wrappedValue: StoryModel(api: api))
    }

    var body: some View {
        ZStack(alignment: .top) {
            Color.black.ignoresSafeArea()
            if model.loading && model.items.isEmpty {
                ProgressView().tint(.white)
            } else if let error = model.errorMessage, model.items.isEmpty {
                FeedStateView(message: error) { Task { await model.load() } }
            } else {
                ScrollView(.vertical) {
                    LazyVStack(spacing: 0) {
                        ForEach(model.items) { item in
                            storyPage(item)
                                .containerRelativeFrame([.horizontal, .vertical])
                        }
                    }
                    .scrollTargetLayout()
                }
                .scrollTargetBehavior(.paging)
                .scrollPosition(id: $currentID)
                .ignoresSafeArea()
            }
            HStack {
                Button { dismiss() } label: {
                    Image(systemName: "chevron.down").font(.title3).foregroundStyle(.white)
                        .frame(width: 40, height: 40)
                        .background(.black.opacity(0.35), in: Circle())
                }
                Spacer()
                Text("竖屏故事 · \(model.items.count)").font(.caption.weight(.semibold)).foregroundStyle(.white)
                    .padding(.horizontal, 12).padding(.vertical, 6)
                    .background(.black.opacity(0.35), in: Capsule())
                Spacer()
                Color.clear.frame(width: 40, height: 40)
            }
            .padding(.horizontal, 16)
            .padding(.top, 10)
        }
        .statusBarHidden(true)
        .task { if model.items.isEmpty { await model.load() } }
        .fullScreenCover(item: $playing) { item in
            VideoPlayerScreen(bvid: item.bvid ?? "", cid: item.cid?.value ?? 0, aid: item.aid?.value ?? 0,
                              title: item.title ?? "", api: api, vault: vault)
        }
    }

    private func storyPage(_ item: FeedItem) -> some View {
        GeometryReader { geo in
            ZStack(alignment: .bottomLeading) {
                AsyncImage(url: URL(string: item.pic ?? "")) { phase in
                    if case .success(let img) = phase {
                        img.resizable().scaledToFill()
                    } else {
                        Rectangle().fill(BiliPalette.warmGradient)
                    }
                }
                .frame(width: geo.size.width, height: geo.size.height)
                .clipped()
                LinearGradient(colors: [.clear, .black.opacity(0.82)], startPoint: .center, endPoint: .bottom)
                    .frame(height: geo.size.height * 0.5)
                    .frame(maxHeight: .infinity, alignment: .bottom)
                VStack(alignment: .leading, spacing: 8) {
                    Text(item.owner?.name ?? "UP主").font(.caption.weight(.semibold)).foregroundStyle(.white.opacity(0.85))
                    Text(item.title ?? "").font(.headline).foregroundStyle(.white).lineLimit(3)
                    HStack(spacing: 14) {
                        Label(compactCount(item.stat?.view?.value ?? 0), systemImage: "play")
                        Label(compactCount(item.stat?.danmaku?.value ?? 0), systemImage: "bubble.left")
                    }
                    .font(.caption)
                    .foregroundStyle(.white.opacity(0.8))
                    Button { playing = item } label: {
                        Label("播放完整视频", systemImage: "play.fill")
                            .font(.caption.weight(.semibold))
                            .foregroundStyle(.white)
                            .padding(.horizontal, 16).padding(.vertical, 9)
                            .background(BiliPalette.rose, in: Capsule())
                    }
                    .buttonStyle(.plain)
                }
                .padding(20)
                .padding(.bottom, 30)
            }
        }
    }
}