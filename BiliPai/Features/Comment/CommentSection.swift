import SwiftUI
import UIKit
import PhotosUI

@MainActor
final class CommentModel: ObservableObject {
    @Published private(set) var comments: [CommentReply] = []
    @Published var sort = 2
    @Published var draft = "" { didSet { saveDraft() } }
    @Published var syncToDynamic = false
    @Published var searchQuery = ""

    var visibleComments: [CommentReply] {
        let q = searchQuery.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !q.isEmpty else { return comments }
        return comments.filter { comment in
            (comment.content?.message ?? "").localizedCaseInsensitiveContains(q) || (comment.member?.uname ?? "").localizedCaseInsensitiveContains(q)
        }
    }
    @Published var replyTarget: CommentReply?
    @Published var replyRootID: Int?
    @Published private(set) var loading = false
    @Published private(set) var errorMessage: String?
    @Published var likeFeedback: String?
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
        draft = UserDefaults.standard.string(forKey: draftKey) ?? ""
    }

    private var draftKey: String { "bilipai.comment.draft.\(type).\(aid)" }

    private func saveDraft() {
        let trimmed = draft.trimmingCharacters(in: .whitespacesAndNewlines)
        if trimmed.isEmpty { UserDefaults.standard.removeObject(forKey: draftKey) }
        else { UserDefaults.standard.set(draft, forKey: draftKey) }
    }

    func load() async {
        loading = true
        errorMessage = nil
        do {
            let payload = try await api.comments(aid: aid, sort: sort, type: type)
            var list = payload.topReplies ?? []
            list.append(contentsOf: payload.replies ?? [])
            let repeatedIDs: Set<Int> = CommentBlockStore.shared.blockRepeatedReplies ? RepeatedReplyDetector.detect(list) : []
            let aiAuthors: Set<Int> = CommentBlockStore.shared.blockAiReplies ? AiReplyDetector.detectAuthors(list) : []
            for comment in list {
                let message = comment.content?.message ?? ""
                let blocked = CommentBlockStore.shared.blocks(comment)
                let jsBlocked = JSPluginRuntime.shared.shouldHideComment(message)
                let blockedUp = BlockedUpStore.shared.isBlocked(comment.mid?.value)
                let repeated = repeatedIDs.contains(comment.rpid?.value ?? 0)
                let isAi = aiAuthors.contains(comment.mid?.value ?? 0)
                if blocked || jsBlocked || blockedUp || repeated || isAi {
                    let reason = isAi ? "AI 回复过滤" : (repeated ? "重复刷屏检测" : (blockedUp ? "UP 主黑名单" : (blocked ? "评论屏蔽规则" : "JS 过滤器")))
                    let keyword: String? = blocked ? CommentBlockStore.shared.keywords.first { !$0.isEmpty && message.localizedCaseInsensitiveContains($0) } : nil
                    FilterHistoryStore.shared.record(kind: "评论", reason: reason, text: message, author: comment.member?.uname ?? "", authorMid: comment.mid?.value, keyword: keyword)
                }
            }
            comments = list.filter { comment in
                !repeatedIDs.contains(comment.rpid?.value ?? 0)
                    && !aiAuthors.contains(comment.mid?.value ?? 0)
                    && !BlockedUpStore.shared.isBlocked(comment.mid?.value)
                    && !CommentBlockStore.shared.blocks(comment)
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

    /// 开始回复某条评论；rootID 为所属根评论 rpid（回复楼中楼时传入）
    func beginReply(to comment: CommentReply, rootID: Int?) {
        replyTarget = comment
        replyRootID = rootID
    }

    func cancelReply() {
        replyTarget = nil
        replyRootID = nil
    }

    /// 发表评论，支持附带最多 4 张图片（先调用 uploadDynamicImage 上传，再以 pictures JSON 字段提交）
    func send(images: [UIImage] = []) async {
        let text = draft.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !text.isEmpty || !images.isEmpty else { return }
        guard vault.isLoggedIn else {
            errorMessage = "请先扫码登录后再发表评论"
            return
        }
        errorMessage = nil
        do {
            var picturePayload: String?
            if !images.isEmpty {
                var uploaded: [DynamicUploadImageData] = []
                for (idx, image) in images.enumerated() {
                    guard let data = image.jpegData(compressionQuality: 0.85) else { continue }
                    let item = try await api.uploadDynamicImage(data: data, fileName: "comment_\(idx).jpg", mimeType: "image/jpeg")
                    uploaded.append(item)
                }
                let payload = uploaded.map { img -> [String: Any] in
                    ["img_src": img.imageUrl ?? "", "img_width": img.imageWidth ?? 0, "img_height": img.imageHeight ?? 0, "img_size": img.imgSize ?? 0]
                }
                if let data = try? JSONSerialization.data(withJSONObject: payload), let encoded = String(data: data, encoding: .utf8) {
                    picturePayload = encoded
                }
            }
            let target = replyTarget
            let root = replyRootID ?? target?.rpid?.value
            let parent = target?.rpid?.value
            let sync = syncToDynamic && type == 1 && target == nil && root == nil
            _ = try await api.addComment(aid: aid, text: text.isEmpty ? " " : text, root: root, reply: parent, type: type, pictures: picturePayload, syncToDynamic: sync)
            draft = ""
            syncToDynamic = false
            replyTarget = nil
            replyRootID = nil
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
            let rawReplies = payload.replies ?? []
            let repeatedIDs: Set<Int> = CommentBlockStore.shared.blockRepeatedReplies ? RepeatedReplyDetector.detect(rawReplies) : []
            let aiAuthors: Set<Int> = CommentBlockStore.shared.blockAiReplies ? AiReplyDetector.detectAuthors(rawReplies) : []
            for sub in rawReplies {
                let message = sub.content?.message ?? ""
                let blocked = CommentBlockStore.shared.blocks(sub)
                let jsBlocked = JSPluginRuntime.shared.shouldHideComment(message)
                let blockedUp = BlockedUpStore.shared.isBlocked(sub.mid?.value)
                let repeated = repeatedIDs.contains(sub.rpid?.value ?? 0)
                let isAi = aiAuthors.contains(sub.mid?.value ?? 0)
                if blocked || jsBlocked || blockedUp || repeated || isAi {
                    let reason = isAi ? "AI 回复过滤" : (repeated ? "重复刷屏检测" : (blockedUp ? "UP 主黑名单" : (blocked ? "评论屏蔽规则" : "JS 过滤器")))
                    let keyword: String? = blocked ? CommentBlockStore.shared.keywords.first { !$0.isEmpty && message.localizedCaseInsensitiveContains($0) } : nil
                    FilterHistoryStore.shared.record(kind: "评论", reason: reason, text: message, author: sub.member?.uname ?? "", authorMid: sub.mid?.value, keyword: keyword)
                }
            }
            let incoming = rawReplies.filter { sub in
                !repeatedIDs.contains(sub.rpid?.value ?? 0)
                    && !aiAuthors.contains(sub.mid?.value ?? 0)
                    && !BlockedUpStore.shared.isBlocked(sub.mid?.value)
                    && !CommentBlockStore.shared.blocks(sub)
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

    /// 删除自己的评论并同步移除楼中楼中的对应回复
    func deleteComment(_ comment: CommentReply) async {
        guard let rpid = comment.rpid?.value, rpid > 0 else { return }
        guard vault.isLoggedIn else { errorMessage = "请先登录后删除评论"; return }
        errorMessage = nil
        do {
            _ = try await api.deleteComment(aid: aid, rpid: rpid, type: type)
            comments.removeAll { $0.rpid?.value == rpid }
            var updated = expandedReplies
            for key in updated.keys {
                updated[key]?.removeAll { $0.rpid?.value == rpid }
            }
            expandedReplies = updated
        } catch {
            errorMessage = error.localizedDescription
        }
    }

    func toggleLike(_ comment: CommentReply) async {
        guard let rpid = comment.rpid?.value else { return }
        guard vault.isLoggedIn else { return }
        let liked = likedIDs.contains(rpid)
        do {
            _ = try await api.likeComment(aid: aid, rpid: rpid, liked: !liked, type: type)
            if liked { likedIDs.remove(rpid) } else { likedIDs.insert(rpid) }
            if CommentLikeFeedbackPolicy.shouldShowLikeFeedbackMessage(success: true, bannerEnabled: vault.likeFeedbackBannerEnabled) {
                let message = CommentLikeFeedbackPolicy.feedbackMessage(liked: !liked)
                likeFeedback = message
                Task { [weak self] in
                    try? await Task.sleep(nanoseconds: 1_800_000_000)
                    if self?.likeFeedback == message { self?.likeFeedback = nil }
                }
            }
        } catch {
            likeFeedback = error.localizedDescription
            errorMessage = error.localizedDescription
        }
    }
}

struct CommentSection: View {
    let api: BiliAPI
    let vault: CredentialVault
    let aid: Int
    let type: Int
    let contextTitle: String
    @StateObject private var model: CommentModel
    @State private var selectedItems: [PhotosPickerItem] = []
    @State private var selectedImages: [UIImage] = []
    @State private var loadingImages = false
    @State private var sending = false
    @State private var shareComment: CommentReply?
    @State private var reportComment: CommentReply?
    @State private var shareToMessageComment: CommentReply?
    @State private var previewCommentImage: DynamicImagePreviewItem?
    @State private var showMentionPicker = false

    init(api: BiliAPI, vault: CredentialVault, aid: Int, type: Int = 1, contextTitle: String = "") {
        self.api = api
        self.vault = vault
        self.aid = aid
        self.type = type
        self.contextTitle = contextTitle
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
            HStack(spacing: 8) {
                Image(systemName: "magnifyingglass").font(.caption).foregroundStyle(.secondary)
                TextField("搜索评论内容或用户", text: $model.searchQuery)
                    .font(.caption)
                if !model.searchQuery.isEmpty {
                    Button { model.searchQuery = "" } label: {
                        Image(systemName: "xmark.circle.fill").font(.caption).foregroundStyle(.secondary)
                    }
                    .buttonStyle(.plain)
                }
            }
            .padding(.horizontal, 10).padding(.vertical, 6)
            .background(.ultraThinMaterial, in: Capsule())
            if let error = model.errorMessage {
                Text(error).font(.caption).foregroundStyle(.orange)
            }
            if let feedback = model.likeFeedback {
                Text(feedback)
                    .font(.caption.weight(.semibold))
                    .foregroundStyle(BiliPalette.rose)
                    .padding(.horizontal, 10).padding(.vertical, 5)
                    .background(.ultraThinMaterial, in: Capsule())
            }
            if let target = model.replyTarget {
                HStack(spacing: 6) {
                    Image(systemName: "arrowshape.turn.up.left").font(.caption).foregroundStyle(BiliPalette.rose)
                    Text("回复 @\(target.member?.uname ?? "用户")").font(.caption).foregroundStyle(BiliPalette.rose).lineLimit(1)
                    Spacer()
                    Button { model.cancelReply() } label: {
                        Image(systemName: "xmark.circle.fill").font(.caption).foregroundStyle(.secondary)
                    }
                    .buttonStyle(.plain)
                }
                .padding(.horizontal, 4)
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
                PhotosPicker(selection: $selectedItems, maxSelectionCount: 4, matching: .images) {
                    Image(systemName: "photo.on.rectangle").foregroundStyle(BiliPalette.sky)
                }
                Button {
                    showMentionPicker = true
                } label: {
                    Image(systemName: "at").foregroundStyle(BiliPalette.sky)
                }
                .buttonStyle(.plain)
                if loadingImages { ProgressView().scaleEffect(0.7) }
                Text("最多 4 张图片").font(.caption2).foregroundStyle(.secondary)
                Spacer()
                if type == 1 && model.replyTarget == nil && model.replyRootID == nil {
                    Button {
                        model.syncToDynamic.toggle()
                    } label: {
                        Label(model.syncToDynamic ? "同步到动态：开" : "同步到动态：关", systemImage: model.syncToDynamic ? "checkmark.circle.fill" : "circle")
                            .font(.caption2)
                            .foregroundStyle(model.syncToDynamic ? BiliPalette.rose : .secondary)
                    }
                    .buttonStyle(.plain)
                }
            }
            if !selectedImages.isEmpty {
                ScrollView(.horizontal, showsIndicators: false) {
                    HStack(spacing: 8) {
                        ForEach(Array(selectedImages.enumerated()), id: \.offset) { idx, image in
                            ZStack(alignment: .topTrailing) {
                                Image(uiImage: image).resizable().scaledToFill()
                                    .frame(width: 60, height: 60)
                                    .clipShape(RoundedRectangle(cornerRadius: 8))
                                Button {
                                    guard selectedImages.indices.contains(idx) else { return }
                                    selectedImages.remove(at: idx)
                                } label: {
                                    Image(systemName: "xmark.circle.fill")
                                        .font(.caption2)
                                        .foregroundStyle(.white, .black.opacity(0.6))
                                }
                                .buttonStyle(.plain)
                                .padding(2)
                            }
                        }
                    }
                }
            }
            HStack(spacing: 8) {
                TextField(model.replyTarget == nil ? "发一条友善的评论…" : "回复 @\(model.replyTarget?.member?.uname ?? "用户")…", text: $model.draft)
                    .textFieldStyle(.roundedBorder)
                Button { Task { await sendComment() } } label: {
                    if sending { ProgressView().scaleEffect(0.7) } else {
                        Image(systemName: "paperplane.fill").foregroundStyle(BiliPalette.rose)
                    }
                }
                .disabled(sending || (model.draft.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty && selectedImages.isEmpty))
            }
            if !model.draft.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty {
                Text("评论草稿已自动保存").font(.caption2).foregroundStyle(.secondary)
            }
            if model.loading && model.comments.isEmpty {
                ProgressView().frame(maxWidth: .infinity)
            } else if model.visibleComments.isEmpty && !model.searchQuery.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty {
                Text("没有匹配的评论").font(.footnote).foregroundStyle(.secondary)
            } else {
                ForEach(model.visibleComments) { comment in commentRow(comment) }
            }
        }
        .task { await model.load() }
        .sheet(item: $shareComment) { comment in
            CommentShareImageSheet(comment: comment, contextTitle: contextTitle)
        }
        .sheet(item: $reportComment) { comment in
            CommentReportSheet(comment: comment, aid: aid, type: type, api: api)
        }
        .sheet(item: $shareToMessageComment) { comment in
            TextShareToMessageSheet(
                api: api, vault: api.vault, title: "分享评论",
                content: "\(comment.member?.uname ?? "用户")：\(comment.content?.message ?? "")\n\(contextTitle)"
            )
        }
        .sheet(isPresented: $showMentionPicker) {
            MentionPickerSheet(api: api) { name in
                model.draft += "@\(name) "
            }
        }
        .sheet(item: $previewCommentImage) { item in
            DynamicImagePreviewSheet(url: item.url)
        }
        .onChange(of: selectedItems) { _, items in
            guard !items.isEmpty else { return }
            Task { await loadSelectedImages(items) }
        }
    }

    private func loadSelectedImages(_ items: [PhotosPickerItem]) async {
        loadingImages = true
        let remaining = max(0, 4 - selectedImages.count)
        var loaded: [UIImage] = []
        for item in items.prefix(remaining) {
            if let data = try? await item.loadTransferable(type: Data.self), let image = UIImage(data: data) {
                loaded.append(Self.resizedImage(image, maxDimension: 1200))
            }
        }
        selectedImages.append(contentsOf: loaded)
        selectedItems = []
        loadingImages = false
    }

    private static func resizedImage(_ image: UIImage, maxDimension: CGFloat) -> UIImage {
        let size = image.size
        let maxSide = max(size.width, size.height)
        guard maxSide > maxDimension, maxSide > 0 else { return image }
        let scale = maxDimension / maxSide
        let newSize = CGSize(width: max(1, size.width * scale), height: max(1, size.height * scale))
        let format = UIGraphicsImageRendererFormat()
        format.scale = 1
        return UIGraphicsImageRenderer(size: newSize, format: format).image { _ in
            image.draw(in: CGRect(origin: .zero, size: newSize))
        }
    }

    private func sendComment() async {
        guard !sending else { return }
        sending = true
        let images = selectedImages
        await model.send(images: images)
        if model.errorMessage == nil { selectedImages = [] }
        sending = false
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
                Button {
                    model.beginReply(to: comment, rootID: nil)
                } label: {
                    Text("回复").font(.caption2.weight(.semibold)).foregroundStyle(.secondary)
                }
                .buttonStyle(.plain)
            }
            Text(comment.content?.message ?? "").font(.footnote)
            if let pictures = comment.content?.pictures, !pictures.isEmpty {
                ScrollView(.horizontal, showsIndicators: false) {
                    HStack(spacing: 6) {
                        ForEach(Array(pictures.prefix(4).enumerated()), id: \.offset) { _, picture in
                            if let src = picture.imgSrc, !src.isEmpty, URL(string: src) != nil {
                                Button {
                                    previewCommentImage = DynamicImagePreviewItem(url: src)
                                } label: {
                                    PosterImage(url: src, ratio: 1, cornerRadius: 8).frame(width: 88, height: 88)
                                }
                                .buttonStyle(.plain)
                            }
                        }
                    }
                }
            }
            if let translated = model.translations[rpid] {
                Text(translated).font(.footnote).foregroundStyle(BiliPalette.sky)
            }
            let replies = model.expandedReplies[rpid] ?? comment.replies ?? []
            if !replies.isEmpty {
                ForEach(replies) { sub in
                    HStack(alignment: .top, spacing: 6) {
                        Text((sub.member?.uname ?? "用户") + ": " + (sub.content?.message ?? ""))
                            .font(.caption)
                            .foregroundStyle(.secondary)
                        Spacer(minLength: 0)
                        Button {
                            model.beginReply(to: sub, rootID: rpid)
                        } label: {
                            Text("回复").font(.caption2.weight(.semibold)).foregroundStyle(.secondary)
                        }
                        .buttonStyle(.plain)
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
            Button {
                shareComment = comment
            } label: {
                Label("生成分享图片", systemImage: "photo")
            }
            Button {
                shareToMessageComment = comment
            } label: {
                Label("分享到私信", systemImage: "paperplane")
            }
            Button(role: .destructive) {
                reportComment = comment
            } label: {
                Label("举报评论", systemImage: "exclamationmark.bubble")
            }
            if let mid = comment.mid?.value, mid == vault.profile?.mid {
                Button(role: .destructive) {
                    Task { await model.deleteComment(comment) }
                } label: {
                    Label("删除评论", systemImage: "trash")
                }
            }
            if let mid = comment.mid?.value, mid > 0 {
                Button(role: .destructive) {
                    _ = CommentBlockStore.shared.add(String(mid), type: .author)
                    Task { await model.load() }
                } label: {
                    Label("屏蔽此用户", systemImage: "person.crop.circle.badge.xmark")
                }
            }
        }
    }
}