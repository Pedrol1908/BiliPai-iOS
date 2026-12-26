import SwiftUI

@MainActor
final class CommentModel: ObservableObject {
    @Published private(set) var comments: [CommentReply] = []
    @Published var sort = 2
    @Published var draft = ""
    @Published private(set) var loading = false
    @Published private(set) var errorMessage: String?
    @Published private(set) var likedIDs: Set<Int> = []
    private let api: BiliAPI
    private let vault: CredentialVault
    let aid: Int

    init(api: BiliAPI, vault: CredentialVault, aid: Int) {
        self.api = api
        self.vault = vault
        self.aid = aid
    }

    func load() async {
        loading = true
        errorMessage = nil
        do {
            let payload = try await api.comments(aid: aid, sort: sort)
            var list = payload.topReplies ?? []
            list.append(contentsOf: payload.replies ?? [])
            comments = list.filter { comment in
                !JSPluginRuntime.shared.shouldHideComment(comment.content?.message ?? "")
            }
        } catch {
            errorMessage = error.localizedDescription
        }
        loading = false
    }

    func selectSort(_ value: Int) async {
        sort = value
        await load()
    }

    func send() async {
        let text = draft.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !text.isEmpty else { return }
        guard vault.isLoggedIn else {
            errorMessage = "请先扫码登录后再发表评论"
            return
        }
        do {
            _ = try await api.addComment(aid: aid, text: text)
            draft = ""
            await load()
        } catch {
            errorMessage = error.localizedDescription
        }
    }

    func toggleLike(_ comment: CommentReply) async {
        guard let rpid = comment.rpid?.value else { return }
        guard vault.isLoggedIn else { return }
        let liked = likedIDs.contains(rpid)
        do {
            _ = try await api.likeComment(aid: aid, rpid: rpid, liked: !liked)
            if liked { likedIDs.remove(rpid) } else { likedIDs.insert(rpid) }
        } catch {
            errorMessage = error.localizedDescription
        }
    }
}

struct CommentSection: View {
    let api: BiliAPI
    let vault: CredentialVault
    let aid: Int
    @StateObject private var model: CommentModel

    init(api: BiliAPI, vault: CredentialVault, aid: Int) {
        self.api = api
        self.vault = vault
        self.aid = aid
        _model = StateObject(wrappedValue: CommentModel(api: api, vault: vault, aid: aid))
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack {
                Text("评论").font(.headline)
                Spacer()
                ForEach([(2, "最热"), (1, "最新")], id: \.0) { option in
                    Button {
                        Task { await model.selectSort(option.0) }
                    } label: {
                        Text(option.1).font(.caption.weight(.semibold))
                            .foregroundStyle(model.sort == option.0 ? .white : .secondary)
                            .padding(.horizontal, 10).padding(.vertical, 5)
                            .background(model.sort == option.0 ? BiliPalette.rose : .clear, in: Capsule())
                    }
                    .buttonStyle(.plain)
                }
            }
            if let error = model.errorMessage {
                Text(error).font(.caption).foregroundStyle(.orange)
            }
            HStack(spacing: 8) {
                TextField("发一条友善的评论…", text: $model.draft)
                    .textFieldStyle(.roundedBorder)
                Button { Task { await model.send() } } label: {
                    Image(systemName: "paperplane.fill").foregroundStyle(BiliPalette.rose)
                }
                .disabled(model.draft.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty)
            }
            if model.loading && model.comments.isEmpty {
                ProgressView().frame(maxWidth: .infinity)
            } else {
                ForEach(model.comments) { comment in commentRow(comment) }
            }
        }
        .task { await model.load() }
    }

    private func commentRow(_ comment: CommentReply) -> some View {
        let rpid = comment.rpid?.value ?? 0
        return VStack(alignment: .leading, spacing: 6) {
            HStack(spacing: 8) {
                AsyncImage(url: URL(string: comment.member?.face ?? "")) { phase in
                    if case .success(let img) = phase { img.resizable().scaledToFill() }
                    else { Circle().fill(BiliPalette.brandGradient) }
                }
                .frame(width: 30, height: 30)
                .clipShape(Circle())
                VStack(alignment: .leading, spacing: 2) {
                    Text(comment.member?.uname ?? "用户").font(.caption.weight(.semibold))
                    if let floor = comment.floor?.value, floor > 0 {
                        Text("#\(floor)").font(.caption2).foregroundStyle(.secondary)
                    }
                }
                Spacer()
                Button { Task { await model.toggleLike(comment) } } label: {
                    Label(compactCount(comment.like?.value ?? 0), systemImage: model.likedIDs.contains(rpid) ? "hand.thumbsup.fill" : "hand.thumbsup")
                        .font(.caption2)
                        .foregroundStyle(model.likedIDs.contains(rpid) ? BiliPalette.rose : .secondary)
                }
                .buttonStyle(.plain)
            }
            Text(comment.content?.message ?? "").font(.footnote)
            if let replies = comment.replies, !replies.isEmpty {
                ForEach(replies) { sub in
                    VStack(alignment: .leading, spacing: 2) {
                        Text((sub.member?.uname ?? "用户") + ": " + (sub.content?.message ?? ""))
                            .font(.caption)
                            .foregroundStyle(.secondary)
                    }
                    .padding(.leading, 12)
                }
            }
        }
        .padding(12)
        .glassSurface(radius: 14)
    }
}