import SwiftUI

@MainActor
final class VideoActionsModel: ObservableObject {
    @Published private(set) var liked = false
    @Published private(set) var coined = false
    @Published private(set) var favorited = false
    @Published private(set) var tripleBusy = false
    @Published var feedback: String?
    private let api: BiliAPI
    private let vault: CredentialVault
    let bvid: String
    let aid: Int
    let folders: [FavoriteFolder]

    init(api: BiliAPI, vault: CredentialVault, bvid: String, aid: Int, folders: [FavoriteFolder]) {
        self.api = api
        self.vault = vault
        self.bvid = bvid
        self.aid = aid
        self.folders = folders
    }

    private var canInteract: Bool { vault.isLoggedIn }

    /// 加载当前账号对该视频的点赞/投币/收藏状态（上游 getVideoRelation）
    func loadRelation() async {
        guard canInteract else { return }
        do {
            let relation = try await api.videoRelation(bvid: bvid, aid: aid)
            if let value = relation.like?.value { liked = value }
            if let value = relation.coin?.value { coined = value }
            if let value = relation.favorite?.value { favorited = value }
        } catch {
            // 关系查询失败不影响按钮默认状态
        }
    }

    func toggleLike() async {
        guard canInteract else { feedback = "请先登录"; return }
        do {
            _ = try await api.likeVideo(bvid: bvid, liked: !liked)
            liked.toggle()
            feedback = liked ? "已点赞" : "已取消点赞"
        } catch { feedback = error.localizedDescription }
    }

    func coin() async {
        guard canInteract else { feedback = "请先登录"; return }
        guard !coined else { feedback = "已投过币"; return }
        do {
            _ = try await api.coinVideo(bvid: bvid, multiply: 2)
            coined = true
            feedback = "已投 2 枚硬币"
        } catch { feedback = error.localizedDescription }
    }

    func favorite(folderID: Int) async {
        guard canInteract else { feedback = "请先登录"; return }
        do {
            _ = try await api.favoriteVideo(bvid: bvid, aid: aid, folderID: folderID)
            favorited = true
            feedback = "已加入收藏夹"
        } catch { feedback = error.localizedDescription }
    }

    /// 一键三连：依次点赞、投币（2 枚）并收藏到指定收藏夹，已完成的步骤自动跳过
    func tripleAction(folderID: Int, folderTitle: String) async {
        guard canInteract else { feedback = "请先登录"; return }
        guard !tripleBusy else { return }
        tripleBusy = true
        defer { tripleBusy = false }
        do {
            if !liked {
                _ = try await api.likeVideo(bvid: bvid, liked: true)
                liked = true
            }
            if !coined {
                _ = try await api.coinVideo(bvid: bvid, multiply: 2)
                coined = true
            }
            if !favorited {
                _ = try await api.favoriteVideo(bvid: bvid, aid: aid, folderID: folderID)
                favorited = true
            }
            feedback = "一键三连成功：已点赞、投币并收藏到「\(folderTitle)」"
        } catch {
            feedback = "一键三连部分完成：\(error.localizedDescription)"
        }
    }
}

struct VideoActionsBar: View {
    let api: BiliAPI
    let vault: CredentialVault
    let bvid: String
    let aid: Int
    let title: String
    let folders: [FavoriteFolder]
    let coverURL: String?
    let authorName: String?
    let authorID: Int?
    let onFoldersChanged: (() -> Void)?
    @StateObject private var model: VideoActionsModel
    @State private var showShare = false
    @State private var showShareOptions = false
    @State private var showFolders = false
    @State private var showTripleFolders = false
    @State private var showNewFolder = false

    init(api: BiliAPI, vault: CredentialVault, bvid: String, aid: Int, title: String, folders: [FavoriteFolder], coverURL: String? = nil, authorName: String? = nil, authorID: Int? = nil, onFoldersChanged: (() -> Void)? = nil) {
        self.api = api
        self.vault = vault
        self.bvid = bvid
        self.aid = aid
        self.title = title
        self.folders = folders
        self.coverURL = coverURL
        self.authorName = authorName
        self.authorID = authorID
        self.onFoldersChanged = onFoldersChanged
        _model = StateObject(wrappedValue: VideoActionsModel(api: api, vault: vault, bvid: bvid, aid: aid, folders: folders))
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 6) {
            HStack(spacing: 10) {
                actionButton(model.liked ? "hand.thumbsup.fill" : "hand.thumbsup", "点赞", active: model.liked) {
                    HapticSettings.shared.likeFeedback()
                    Task { await model.toggleLike() }
                }
                actionButton(model.coined ? "dot.circle.and.cursor" : "yensquare", "投币", active: model.coined) {
                    HapticSettings.shared.likeFeedback()
                    Task { await model.coin() }
                }
                actionButton(model.favorited ? "star.fill" : "star", "收藏", active: model.favorited) {
                    HapticSettings.shared.likeFeedback()
                    if folders.isEmpty { Task { await model.favorite(folderID: 0) } }
                    else { showFolders = true }
                }
                actionButton("square.and.arrow.up", "分享", active: false) { showShareOptions = true }
                actionButton(model.liked && model.coined && model.favorited ? "heart.circle.fill" : "heart.circle", "三连", active: model.liked && model.coined && model.favorited) {
                    HapticSettings.shared.likeFeedback()
                    if folders.isEmpty {
                        Task { await model.tripleAction(folderID: 0, folderTitle: "默认收藏夹") }
                    } else {
                        showTripleFolders = true
                    }
                }
                Spacer()
            }
            if let feedback = model.feedback {
                Text(feedback).font(.caption2).foregroundStyle(BiliPalette.sky)
            }
        }
        .task(id: bvid) { await model.loadRelation() }
        .sheet(isPresented: $showShareOptions) {
            VideoShareOptionsSheet(api: api, vault: vault, bvid: bvid, aid: aid, title: title, coverURL: coverURL, author: authorName, authorID: authorID) {
                showShare = true
            }
        }
        .sheet(isPresented: $showShare) {
            ShareSheet(items: [title, VideoShare.url(bvid: bvid)])
        }
        .sheet(isPresented: $showTripleFolders) {
            NavigationStack {
                List {
                    Section("选择三连收藏夹") {
                        ForEach(folders) { folder in
                            Button(folder.title ?? "收藏夹") {
                                showTripleFolders = false
                                Task { await model.tripleAction(folderID: folder.id, folderTitle: folder.title ?? "收藏夹") }
                            }
                        }
                    }
                }
                .navigationTitle("一键三连")
                .navigationBarTitleDisplayMode(.inline)
                .toolbar { ToolbarItem(placement: .topBarTrailing) { Button("取消") { showTripleFolders = false } } }
            }
        }
        .sheet(isPresented: $showFolders) {
            NavigationStack {
                List {
                    Section {
                        Button { showNewFolder = true } label: {
                            Label("新建收藏夹", systemImage: "folder.badge.plus")
                        }
                    }
                    Section("选择收藏夹") {
                        ForEach(folders) { folder in
                            Button(folder.title ?? "收藏夹") {
                                Task { await model.favorite(folderID: folder.id); showFolders = false }
                            }
                        }
                    }
                }
                .navigationTitle("选择收藏夹")
                .toolbar { ToolbarItem(placement: .topBarTrailing) { Button("取消") { showFolders = false } } }
                .sheet(isPresented: $showNewFolder) {
                    FavoriteFolderEditorSheet(api: api, folder: nil) {
                        showNewFolder = false
                        showFolders = false
                        onFoldersChanged?()
                    }
                }
            }
        }
    }

    private func actionButton(_ icon: String, _ label: String, active: Bool, action: @escaping () -> Void) -> some View {
        Button(action: action) {
            VStack(spacing: 3) {
                Image(systemName: icon).font(.system(size: 18))
                Text(label).font(.caption2)
            }
            .foregroundStyle(active ? BiliPalette.rose : .primary)
            .frame(minWidth: 48)
            .padding(.vertical, 8)
            .glassSurface(radius: 12)
        }
        .buttonStyle(.plain)
    }
}