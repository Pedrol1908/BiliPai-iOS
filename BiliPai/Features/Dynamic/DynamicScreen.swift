import SwiftUI
import UIKit

private enum DynamicSheet: Identifiable {
    case comment(DynamicEntry)
    case repost(DynamicEntry)
    case reaction(DynamicEntry)
    case messageShare(DynamicEntry)

    var id: String {
        switch self {
        case .comment(let entry): return "comment-\(entry.id)"
        case .repost(let entry): return "repost-\(entry.id)"
        case .reaction(let entry): return "reaction-\(entry.id)"
        case .messageShare(let entry): return "message-\(entry.id)"
        }
    }
}

@MainActor
final class DynamicModel: ObservableObject {
    @Published private(set) var items: [DynamicEntry] = []
    @Published private(set) var loading = false
    @Published private(set) var errorMessage: String?
    private let api: BiliAPI
    init(api: BiliAPI) { self.api = api }

    func load() async {
        loading = true
        errorMessage = nil
        do {
            let raw = try await api.dynamics()
            items = raw.filter { entry in
                let parsed = DynamicModel.parseCard(entry.card)
                let author = entry.displayUser?.uname
                let blocked = AppearanceSettings.shared.filterStore.blocksText(parsed.text, author: author)
                if blocked {
                    let rule = AppearanceSettings.shared.filterStore.rules.first { rule in
                        guard rule.enabled else { return false }
                        let hitKeyword = rule.keywords.contains { !$0.isEmpty && parsed.text.localizedCaseInsensitiveContains($0) }
                        let hitAuthor = author.map { name in rule.blockedAuthors.contains { !$0.isEmpty && name.localizedCaseInsensitiveContains($0) } } ?? false
                        return hitKeyword || hitAuthor
                    }
                    let keyword = rule?.keywords.first { !$0.isEmpty && parsed.text.localizedCaseInsensitiveContains($0) }
                    FilterHistoryStore.shared.record(kind: "动态", reason: rule.map { "规则：\($0.name)" } ?? "信息流过滤规则", text: parsed.text, author: author ?? "", authorMid: entry.displayUser?.uid?.value, keyword: keyword)
                }
                return !blocked
            }
        }
        catch { errorMessage = error.localizedDescription }
        loading = false
    }

    static func parseCard(_ json: String?) -> (text: String, images: [String]) {
        guard let json, let data = json.data(using: .utf8),
              let obj = try? JSONSerialization.jsonObject(with: data) as? [String: Any] else {
            return ("", [])
        }
        let desc = (obj["desc"] as? String) ?? (obj["content"] as? String) ?? ""
        var images: [String] = []
        if let pics = obj["pictures"] as? [[String: Any]] {
            images = pics.compactMap { $0["img_src"] as? String }
        } else if let pic = obj["pic"] as? String, !pic.isEmpty {
            images = [pic]
        }
        return (desc, images)
    }
}

struct DynamicScreen: View {
    let api: BiliAPI
    let vault: CredentialVault
    @StateObject private var model: DynamicModel
    @State private var mode = 0
    @State private var likedIDs: Set<String> = []
    @State private var likeHint: String?
    @State private var activeSheet: DynamicSheet?
    @State private var deleteEntry: DynamicEntry?
    @State private var showComposer = false
    @State private var shareImageEntry: DynamicEntry?
    @State private var editingID: String?
    @State private var editingText = ""
    @State private var query = ""
    @State private var expandedDynamicIDs: Set<String> = []
    @State private var previewImage: DynamicImagePreviewItem?

    private var filteredItems: [DynamicEntry] {
        let q = query.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !q.isEmpty else { return model.items }
        return model.items.filter { entry in
            let parsed = DynamicModel.parseCard(entry.card)
            return parsed.text.localizedCaseInsensitiveContains(q) || (entry.displayUser?.uname ?? "").localizedCaseInsensitiveContains(q)
        }
    }

    init(api: BiliAPI, vault: CredentialVault) {
        self.api = api
        self.vault = vault
        _model = StateObject(wrappedValue: DynamicModel(api: api))
    }

    var body: some View {
        NavigationStack {
            Group {
                if mode == 1 {
                    FollowingFeedView(api: api, vault: vault)
                } else {
                    dynamicList
                }
            }
            .navigationTitle("动态")
            .toolbar {
                ToolbarItem(placement: .principal) {
                    Picker("动态模式", selection: $mode) {
                        Text("推荐").tag(0)
                        Text("关注").tag(1)
                    }
                    .pickerStyle(.segmented)
                    .frame(width: 150)
                }
                ToolbarItem(placement: .topBarTrailing) {
                    Button {
                        editingID = nil
                        editingText = ""
                        showComposer = true
                    } label: {
                        Image(systemName: "square.and.pencil")
                    }
                }
            }
            .alert(deleteAlertTitle, isPresented: Binding(
                get: { deleteEntry != nil },
                set: { if !$0 { deleteEntry = nil } }
            )) {
                Button(deleteConfirmLabel, role: .destructive) {
                    if let entry = deleteEntry { Task { await deleteDynamic(entry) } }
                }
                Button("取消", role: .cancel) { deleteEntry = nil }
            } message: {
                Text(deleteAlertMessage)
            }
            .sheet(isPresented: $showComposer) {
                DynamicComposerSheet(api: api, vault: vault, editingID: editingID, initialText: editingText) {
                    Task { await model.load() }
                }
            }
            .sheet(item: $shareImageEntry) { entry in
                DynamicShareImageSheet(entry: entry)
            }
            .sheet(item: $activeSheet) { sheet in
                switch sheet {
                case .comment(let entry):
                    DynamicCommentsSheet(entry: entry, api: api, vault: vault)
                case .repost(let entry):
                    RepostSheet(entry: entry, api: api, vault: vault)
                case .reaction(let entry):
                    DynamicReactionSheet(entry: entry, api: api, vault: vault)
                case .messageShare(let entry):
                    DynamicShareToMessageSheet(entry: entry, api: api, vault: vault)
                }
            }
        }
    }

    private var dynamicList: some View {
        List {
                if let error = model.errorMessage {
                    FeedStateView(message: error) { Task { await model.load() } }
                    .listRowSeparator(.hidden)
                } else if filteredItems.isEmpty && !model.items.isEmpty {
                    Text("没有匹配的动态").font(.footnote).foregroundStyle(.secondary)
                        .listRowSeparator(.hidden)
                } else {
                    ForEach(filteredItems) { entry in
                        dynamicRow(entry)
                            .listRowSeparator(.hidden)
                            .listRowInsets(EdgeInsets(top: 8, leading: 14, bottom: 8, trailing: 14))
                    }
                }
            }
            .listStyle(.plain)
            .searchable(text: $query, prompt: "搜索动态内容或作者")
            .refreshable { await model.load() }
            .task { if model.items.isEmpty { await model.load() } }
            .overlay { if model.loading { ProgressView().tint(BiliPalette.rose) } }
            .sheet(item: $previewImage) { item in
                DynamicImagePreviewSheet(url: item.url)
            }
    }

    private func dynamicRow(_ entry: DynamicEntry) -> some View {
        let parsed = DynamicModel.parseCard(entry.card)
        let dynID = entry.id
        let liked = likedIDs.contains(dynID)
        let expanded = expandedDynamicIDs.contains(dynID)
        let isLong = parsed.text.count > 90 || parsed.text.filter { $0 == "\n" }.count > 3
        return VStack(alignment: .leading, spacing: 10) {
            HStack(spacing: 10) {
                AsyncImage(url: URL(string: entry.displayUser?.face ?? "")) { phase in
                    if case .success(let img) = phase { img.resizable().scaledToFill() }
                    else { Circle().fill(BiliPalette.brandGradient) }
                }
                .frame(width: 36, height: 36)
                .clipShape(Circle())
                Text(entry.displayUser?.uname ?? "哔哩用户")
                    .font(.subheadline.weight(.semibold))
                Spacer()
                if let ts = entry.displayTimestamp?.value {
                    let timeText = DynamicTimePolicy.resolveDynamicAuthorTimeText(pubTime: "刚刚", pubTs: ts)
                    Text(timeText).font(.caption2).foregroundStyle(.secondary)
                }
            }
            if !parsed.text.isEmpty {
                Text(parsed.text).font(.footnote).lineLimit(expanded ? nil : 6)
                if isLong {
                    Button(expanded ? "收起" : "展开全文") {
                        if expanded { expandedDynamicIDs.remove(dynID) }
                        else { expandedDynamicIDs.insert(dynID) }
                    }
                    .font(.caption2.weight(.semibold))
                    .foregroundStyle(BiliPalette.rose)
                    .buttonStyle(.plain)
                }
            }
            if !parsed.images.isEmpty {
                ScrollView(.horizontal, showsIndicators: false) {
                    HStack(spacing: 8) {
                        ForEach(parsed.images.prefix(4), id: \.self) { url in
                            Button {
                                previewImage = DynamicImagePreviewItem(url: url)
                            } label: {
                                PosterImage(url: url, ratio: 1, cornerRadius: 10)
                                    .frame(width: 110)
                            }
                            .buttonStyle(.plain)
                        }
                    }
                }
            }
            HStack(spacing: 10) {
                Button {
                    guard vault.isLoggedIn else { likeHint = "登录后可点赞动态"; return }
                    guard !dynID.hasPrefix("card-") else { return }
                    Task {
                        do {
                            _ = try await api.likeDynamic(dynamicID: dynID, liked: !liked)
                            if liked { likedIDs.remove(dynID) } else { likedIDs.insert(dynID) }
                            likeHint = liked ? "已取消点赞" : "已点赞"
                        } catch { likeHint = error.localizedDescription }
                    }
                } label: {
                    Label(liked ? "已赞" : "赞", systemImage: liked ? "hand.thumbsup.fill" : "hand.thumbsup")
                        .font(.caption.weight(.semibold))
                        .foregroundStyle(liked ? BiliPalette.rose : .secondary)
                }
                .buttonStyle(.plain)
                Button {
                    guard entry.numericID != nil else { return }
                    activeSheet = .comment(entry)
                } label: {
                    Label("评论", systemImage: "bubble.left")
                        .font(.caption.weight(.semibold))
                        .foregroundStyle(.secondary)
                }
                .buttonStyle(.plain)
                Button {
                    guard entry.numericID != nil else { return }
                    activeSheet = .repost(entry)
                } label: {
                    Label("转发", systemImage: "arrowshape.turn.up.right")
                        .font(.caption.weight(.semibold))
                        .foregroundStyle(.secondary)
                }
                .buttonStyle(.plain)
                Button {
                    guard entry.numericID != nil else { return }
                    activeSheet = .reaction(entry)
                } label: {
                    Label("互动", systemImage: "person.2")
                        .font(.caption.weight(.semibold))
                        .foregroundStyle(.secondary)
                }
                .buttonStyle(.plain)
                Button {
                    guard entry.numericID != nil else { return }
                    activeSheet = .messageShare(entry)
                } label: {
                    Label("私信", systemImage: "paperplane")
                        .font(.caption.weight(.semibold))
                        .foregroundStyle(.secondary)
                }
                .buttonStyle(.plain)
                if isOwnDynamic(entry) {
                    Menu {
                        if parsed.images.isEmpty, let dynID = dynamicIDString(entry) {
                            Button {
                                editingID = dynID
                                editingText = parsed.text
                                showComposer = true
                            } label: {
                                Label("编辑动态", systemImage: "pencil")
                            }
                        }
                        Button {
                            Task { await setTop(entry, true) }
                        } label: {
                            Label("置顶动态", systemImage: "pin")
                        }
                        Button {
                            Task { await setTop(entry, false) }
                        } label: {
                            Label("取消置顶", systemImage: "pin.slash")
                        }
                        Button {
                            Task { await setVisibility(entry, isPrivate: true) }
                        } label: {
                            Label("设为仅自己可见", systemImage: "eye.slash")
                        }
                        Button {
                            Task { await setVisibility(entry, isPrivate: false) }
                        } label: {
                            Label("设为公开", systemImage: "eye")
                        }
                        Divider()
                        Button(role: .destructive) {
                            deleteEntry = entry
                        } label: {
                            Label("删除", systemImage: "trash")
                        }
                    } label: {
                        Label("更多", systemImage: "ellipsis.circle")
                            .font(.caption.weight(.semibold))
                            .foregroundStyle(.secondary)
                    }
                    .buttonStyle(.plain)
                }
                if let hint = likeHint { Text(hint).font(.caption2).foregroundStyle(.secondary) }
                Spacer()
            }
        }
        .padding(12)
        .glassSurface(radius: 16)
        .contextMenu {
            if !parsed.text.isEmpty {
                Button {
                    UIPasteboard.general.string = parsed.text
                    likeHint = "已复制动态内容"
                } label: {
                    Label("复制动态文字", systemImage: "doc.on.doc")
                }
            }
            if let id = dynamicIDString(entry) {
                Button {
                    UIPasteboard.general.string = "https://t.bilibili.com/\(id)"
                    likeHint = "已复制动态链接"
                } label: {
                    Label("复制动态链接", systemImage: "link")
                }
            }
            Button {
                shareImageEntry = entry
            } label: {
                Label("生成分享图片", systemImage: "photo")
            }
        }
    }

    private func isOwnDynamic(_ entry: DynamicEntry) -> Bool {
        guard vault.isLoggedIn, let uid = entry.displayUser?.uid?.value, let mid = vault.profile?.mid else { return false }
        return uid == mid
    }

    private func dynamicIDString(_ entry: DynamicEntry) -> String? {
        let id = entry.dynamicId.map({ String($0.value) }) ?? entry.desc?.dynamicId.map({ String($0.value) }) ?? ""
        return id.isEmpty ? nil : id
    }

    /// 置顶 / 取消置顶自己的动态（上游 setDynamicTop / removeDynamicTop）
    private func setTop(_ entry: DynamicEntry, _ top: Bool) async {
        guard let id = dynamicIDString(entry) else { likeHint = "该动态缺少 ID"; return }
        do {
            _ = try await api.setDynamicTop(dynamicID: id, top: top)
            likeHint = top ? "已置顶动态" : "已取消置顶"
            await model.load()
        } catch {
            likeHint = error.localizedDescription
        }
    }

    /// 设置动态可见范围（上游 setDynamicVisibility）
    private func setVisibility(_ entry: DynamicEntry, isPrivate: Bool) async {
        guard let id = dynamicIDString(entry) else { likeHint = "该动态缺少 ID"; return }
        guard let typeValue = BiliAPI.dynamicReactionType(entry.type), typeValue > 0 else {
            likeHint = "该动态类型不支持设置可见范围"
            return
        }
        do {
            _ = try await api.setDynamicVisibility(dynamicID: id, dynType: Int(typeValue), isPrivate: isPrivate)
            likeHint = isPrivate ? "已设为仅自己可见" : "已设为公开"
            await model.load()
        } catch {
            likeHint = error.localizedDescription
        }
    }

    /// 把网络层 `DynamicEntry` 适配为策略层 `DynamicItem`（补齐 THREE_POINT_DELETE 菜单项参数）。
    private func dynamicDeleteItem(_ entry: DynamicEntry) -> DynamicItem {
        let id = dynamicIDString(entry) ?? entry.id
        let dynType = BiliAPI.dynamicReactionType(entry.type).map { Int($0) }
        let params = DynamicThreePointParams(dyn_id_str: id, dyn_type: dynType, rid_str: entry.basic?.ridStr)
        let deleteItem = DynamicThreePointItem(type: "THREE_POINT_DELETE", label: "删除", params: params, modal: nil)
        return DynamicItem(id_str: id, type: dynType ?? 0, visible: true, modules: DynamicModules(module_more: DynamicMoreModule(three_point_items: [deleteItem])))
    }

    private func dynamicDeleteAction(for entry: DynamicEntry) -> DynamicDeleteAction? {
        DynamicDeletePolicy.resolveDynamicDeleteAction(dynamicDeleteItem(entry))
    }

    private var deleteAlertTitle: String {
        deleteEntry.flatMap { dynamicDeleteAction(for: $0)?.title } ?? "要删除这条动态吗？"
    }

    private var deleteAlertMessage: String {
        deleteEntry.flatMap { dynamicDeleteAction(for: $0)?.content } ?? "动态删除后将无法恢复，请谨慎操作"
    }

    private var deleteConfirmLabel: String {
        deleteEntry.flatMap { dynamicDeleteAction(for: $0)?.confirmText } ?? "删除"
    }

    /// 删除自己的动态（适配上游 DynamicDeletePolicy：确认弹窗 → x/dynamic/feed/operate/remove → 重新加载）
    private func deleteDynamic(_ entry: DynamicEntry) async {
        guard let action = dynamicDeleteAction(for: entry) else {
            likeHint = "该动态缺少 ID，无法删除"
            deleteEntry = nil
            return
        }
        do {
            _ = try await api.deleteDynamic(dynamicID: action.dynamicId, dynType: action.dynType, ridStr: action.rid)
            deleteEntry = nil
            likeHint = "已删除动态"
            await model.load()
        } catch {
            deleteEntry = nil
            likeHint = error.localizedDescription
        }
    }

    private static func relativeTime(_ ts: Int) -> String {
        DynamicTimePolicy.formatPublishTime(timestampSeconds: ts)
    }
}