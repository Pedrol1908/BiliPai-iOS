import SwiftUI

@MainActor
final class VideoShareToMessageModel: ObservableObject {
    @Published private(set) var targets: [MessageShareTarget] = []
    @Published private(set) var loading = false
    @Published private(set) var sending = false
    @Published private(set) var errorMessage: String?
    @Published private(set) var status: String?
    @Published var selected: Set<Int64> = []
    private let api: BiliAPI
    private let vault: CredentialVault
    private let bvid: String
    private let aid: Int?
    private let title: String
    private let coverURL: String?
    private let author: String?
    private let authorID: Int?

    init(api: BiliAPI, vault: CredentialVault, bvid: String, aid: Int?, title: String, coverURL: String?, author: String?, authorID: Int?) {
        self.api = api
        self.vault = vault
        self.bvid = bvid
        self.aid = aid
        self.title = title
        self.coverURL = coverURL
        self.author = author
        self.authorID = authorID
    }

    var isLoggedIn: Bool { vault.isLoggedIn }

    func load() async {
        guard !loading else { return }
        guard isLoggedIn else { errorMessage = "请先登录后再分享到私信"; return }
        loading = true
        errorMessage = nil
        do { targets = try await api.messageShareTargets(size: 10) }
        catch { errorMessage = error.localizedDescription }
        loading = false
    }

    func toggle(_ target: MessageShareTarget) {
        if selected.contains(target.mid) { selected.remove(target.mid) } else { selected.insert(target.mid) }
    }

    func send() async {
        guard !sending, !selected.isEmpty else { return }
        guard isLoggedIn else { errorMessage = "请先登录后再分享到私信"; return }
        sending = true
        errorMessage = nil
        status = nil
        let content = BiliAPI.videoShareCardContent(bvid: bvid, title: title, coverURL: coverURL, author: author, aid: aid, authorID: authorID)
        let pending = selected
        var success = 0
        var failed = 0
        var lastError: String?
        for mid in pending {
            do {
                _ = try await api.sendDynamicShare(receiverID: mid, content: content)
                success += 1
                selected.remove(mid)
            } catch {
                failed += 1
                lastError = error.localizedDescription
            }
        }
        status = failed == 0 ? "已发送给 \(success) 位好友" : "已发送 \(success) 人，\(failed) 人失败" + (lastError.map { "：\($0)" } ?? "")
        sending = false
    }
}

/// 分享视频给站内好友（复用 ImInterface/ShareList + SendMsg 分享卡片）
struct VideoShareToMessageSheet: View {
    let api: BiliAPI
    let vault: CredentialVault
    let bvid: String
    let aid: Int?
    let title: String
    let coverURL: String?
    let author: String?
    let authorID: Int?
    @StateObject private var model: VideoShareToMessageModel
    @Environment(\.dismiss) private var dismiss

    init(api: BiliAPI, vault: CredentialVault, bvid: String, aid: Int?, title: String, coverURL: String?, author: String?, authorID: Int?) {
        self.api = api
        self.vault = vault
        self.bvid = bvid
        self.aid = aid
        self.title = title
        self.coverURL = coverURL
        self.author = author
        self.authorID = authorID
        _model = StateObject(wrappedValue: VideoShareToMessageModel(api: api, vault: vault, bvid: bvid, aid: aid, title: title, coverURL: coverURL, author: author, authorID: authorID))
    }

    var body: some View {
        NavigationStack {
            List {
                Section("分享内容") {
                    HStack(spacing: 10) {
                        PosterImage(url: coverURL, ratio: 16.0 / 9.0, cornerRadius: 8).frame(width: 100)
                        VStack(alignment: .leading, spacing: 3) {
                            Text(title.isEmpty ? "B站视频" : title).font(.subheadline.weight(.semibold)).lineLimit(2)
                            if let author, !author.isEmpty {
                                Text(author).font(.caption2).foregroundStyle(.secondary)
                            }
                        }
                    }
                }
                Section("选择好友") {
                    if model.loading { ProgressView().tint(BiliPalette.rose) }
                    else if model.targets.isEmpty {
                        Text(model.isLoggedIn ? "暂无可分享联系人" : "请先登录").font(.caption).foregroundStyle(.secondary)
                    } else {
                        ForEach(model.targets) { target in
                            Button { model.toggle(target) } label: {
                                HStack(spacing: 10) {
                                    AsyncImage(url: URL(string: target.avatarUrl ?? "")) { phase in
                                        if case .success(let img) = phase { img.resizable().scaledToFill() }
                                        else { Circle().fill(BiliPalette.brandGradient) }
                                    }
                                    .frame(width: 34, height: 34).clipShape(Circle())
                                    Text(target.name ?? "好友").font(.subheadline)
                                    Spacer()
                                    Image(systemName: model.selected.contains(target.mid) ? "checkmark.circle.fill" : "circle")
                                        .foregroundStyle(model.selected.contains(target.mid) ? BiliPalette.rose : .secondary)
                                }
                            }
                            .buttonStyle(.plain)
                        }
                    }
                }
                if let error = model.errorMessage {
                    Section { Text(error).font(.caption).foregroundStyle(.orange) }
                }
                if let status = model.status {
                    Section { Text(status).font(.caption).foregroundStyle(BiliPalette.sky) }
                }
            }
            .navigationTitle("分享到私信")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .topBarLeading) { Button("取消") { dismiss() } }
                ToolbarItem(placement: .topBarTrailing) {
                    Button { Task { await model.send() } } label: {
                        if model.sending { ProgressView() } else { Text("发送").bold() }
                    }
                    .disabled(model.sending || model.selected.isEmpty)
                }
            }
            .task { if model.targets.isEmpty && !model.loading { await model.load() } }
        }
    }
}
