import SwiftUI
import UIKit

@MainActor
final class CommentModel: ObservableObject {
    @Published private(set) var comments: [CommentReply] = []
    @Published var sort = 2
    @Published var draft = ""
    @Published private(set) var loading = false
    @Published private(set) var errorMessage: String?
    @Published private(set) var likedIDs: Set<Int> = []
    @Published private(set) var expandedReplies: [Int: [CommentReply]] = [:]
    @Published private(set) var loadingReplies: Set<Int> = []
    @Published private(set) var translations: [Int: String] = [:]
    @Published private(set) var translating: Set<Int> = []
    private var replyPages: [Int: Int] = [:]
    private let api: BiliAPI
    private let vault: CredentialVault
    let aid: Int
    let type: Int

    init(api: BiliAPI, vault: CredentialVault, aid: Int, type: Int = 1) {
        self.api = api
        self.vault = vault
        self.aid = aid
        self.type = type
    }

    func load() async {
        loading = true
        errorMessage = nil
        do {
            let payload = try await api.comments(aid: aid, sort: sort, type: type)
            var list = payload.topReplies ?? []
            list.append(contentsOf: payload.replies ?? [])
            comments = list.filter { comment in
                !CommentBlockStore.shared.blocks(comment)
                    && !JSPluginRuntime.shared.shouldHideComment(comment.content?.message ?? "")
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
            _ = try await api.addComment(aid: aid, text: text, type: type)
            draft = ""
            await load()
        } catch {
            errorMessage = error.localizedDescription
        }
    }

    /// 楼中楼分页加载（适配上游 SubReplyPagingSource）
    func loadMoreReplies(for comment: CommentReply) async {
        guard let root = comment.rpid?.value else { return }
        guard !loadingReplies.contains(root) else { return }
        loadingReplies.insert(root)
        let nextPage = replyPages[root] ?? 1
        do {
            let payload = try await api.subComments(aid: aid, root: root, page: nextPage, type: type)
            let incoming = (payload.replies ?? []).filter { sub in
                !CommentBlockStore.shared.blocks(sub)
                    && !JSPluginRuntime.shared.shouldHideComment(sub.content?.message ?? "")
            }
            var current = expandedReplies[root] ?? (comment.replies ?? [])
            let existing = Set(current.compactMap { $0.rpid?.value })
            current.append(contentsOf: incoming.filter { !existing.contains($0.rpid?.value ?? 0) })
            expandedReplies[root] = current
            replyPages[root] = nextPage + 1
        } catch {
            errorMessage = error.localizedDescription
        }
        loadingReplies.remove(root)
    }

    /// 评论翻译（适配上游 CommentGrpcRepository.translateReply：再点一次恢复原文）
    func toggleTranslation(_ comment: CommentReply) async {
        guard let rpid = comment.rpid?.value, rpid > 0 else { return }
        if translations[rpid] != nil {
            translations.removeValue(forKey: rpid)
            return
        }
        guard !translating.contains(rpid) else { return }
        translating.insert(rpid)
        errorMessage = nil
        do {
            if let text = try await api.translateReply(type: type, oid: aid, rpid: rpid), !text.isEmpty {
                translations[rpid] = text
            } else {
                errorMessage = "该评论暂无可用翻译"
            }
        } catch {
            errorMessage = error.localizedDescription
        }
        translating.remove(rpid)
    }

    func toggleLike(_ comment: CommentReply) async {
        guard let rpid = comment.rpid?.value else { return }
        guard vault.isLoggedIn else { return }
        let liked = likedIDs.contains(rpid)
        do {
            _ = try await api.likeComment(aid: aid, rpid: rpid, liked: !liked, type: type)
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
    let type: Int
    @StateObject private var model: CommentModel

    init(api: BiliAPI, vault: CredentialVault, aid: Int, type: Int = 1) {
        self.api = api
        self.vault = vault
        self.aid = aid
        self.type = type
        _model = StateObject(wrappedValue: CommentModel(api: api, vault: vault, aid: aid, type: type))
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
            ScrollView(.horizontal, showsIndicators: false) {
                HStack(spacing: 8) {
                    ForEach(["😂", "👍", "❤️", "666", "233", "🎉", "支持", "好耶"], id: \.self) { emoji in
                        Button { model.draft += emoji } label: {
                            Text(emoji).font(.callout)
                                .padding(.horizontal, 8).padding(.vertical, 4)
                                .background(.ultraThinMaterial, in: Capsule())
                        }
                        .buttonStyle(.plain)
                    }
                }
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
                Button { Task { await model.toggleTranslation(comment) } } label: {
                    if model.translating.contains(rpid) {
                        ProgressView().controlSize(.mini)
                    } else {
                        Text(model.translations[rpid] == nil ? "翻译" : "原文")
                            .font(.caption2.weight(.semibold))
                            .foregroundStyle(BiliPalette.sky)
                    }
                }
                .buttonStyle(.plain)
                Button { Task { await model.toggleLike(comment) } } label: {
                    Label(compactCount(comment.like?.value ?? 0), systemImage: model.likedIDs.contains(rpid) ? "hand.thumbsup.fill" : "hand.thumbsup")
                        .font(.caption2)
                        .foregroundStyle(model.likedIDs.contains(rpid) ? BiliPalette.rose : .secondary)
                }
                .buttonStyle(.plain)
            }
            Text(comment.content?.message ?? "").font(.footnote)
            if let translated = model.translations[rpid] {
                Text(translated).font(.footnote).foregroundStyle(BiliPalette.sky)
            }
            let replies = model.expandedReplies[rpid] ?? comment.replies ?? []
            if !replies.isEmpty {
                ForEach(replies) { sub in
                    VStack(alignment: .leading, spacing: 2) {
                        Text((sub.member?.uname ?? "用户") + ": " + (sub.content?.message ?? ""))
                            .font(.caption)
                            .foregroundStyle(.secondary)
                    }
                    .padding(.leading, 12)
                }
            }
            if let total = comment.rcount?.value, total > replies.count {
                Button {
                    Task { await model.loadMoreReplies(for: comment) }
                } label: {
                    Text(model.loadingReplies.contains(rpid) ? "加载回复中…" : "查看全部 \(total) 条回复")
                        .font(.caption.weight(.semibold))
                        .foregroundStyle(BiliPalette.sky)
                }
                .buttonStyle(.plain)
                .padding(.leading, 12)
            }
        }
        .padding(12)
        .glassSurface(radius: 14)
        .contextMenu {
            Button {
                UIPasteboard.general.string = comment.content?.message ?? ""
            } label: {
                Label("复制评论", systemImage: "doc.on.doc")
            }
        }
    }
}