import SwiftUI

enum MessageCenterTab: Int, CaseIterable, Identifiable {
    case reply, at, like, system
    var id: Int { rawValue }
    var title: String {
        switch self {
        case .reply: return "回复我的"
        case .at: return "@我的"
        case .like: return "收到的赞"
        case .system: return "系统通知"
        }
    }
}

@MainActor
final class MessageCenterModel: ObservableObject {
    @Published var tab: MessageCenterTab = .reply
    @Published private(set) var unread: MessageFeedUnread?
    @Published private(set) var replyItems: [MessageFeedReplyItem] = []
    @Published private(set) var atItems: [MessageFeedAtItem] = []
    @Published private(set) var likeItems: [MessageFeedLikeItem] = []
    @Published private(set) var systemItems: [SystemNoticeItem] = []
    @Published private(set) var loading = false
    @Published private(set) var errorMessage: String?
    @Published private(set) var hasMore = true
    private var replyCursor: MessageFeedCursor?
    private var atCursor: MessageFeedCursor?
    private var likeCursor: MessageFeedCursor?
    private var systemCursor: Int?
    private let api: BiliAPI

    init(api: BiliAPI) { self.api = api }

    var hasContent: Bool {
        switch tab {
        case .reply: return !replyItems.isEmpty
        case .at: return !atItems.isEmpty
        case .like: return !likeItems.isEmpty
        case .system: return !systemItems.isEmpty
        }
    }

    func loadUnread() async {
        unread = try? await api.messageFeedUnread()
    }

    func load(reset: Bool = false) async {
        if reset {
            hasMore = true
            replyCursor = nil; atCursor = nil; likeCursor = nil; systemCursor = nil
            switch tab {
            case .reply: replyItems = []
            case .at: atItems = []
            case .like: likeItems = []
            case .system: systemItems = []
            }
        }
        guard !loading, hasMore || reset else { return }
        loading = true
        errorMessage = nil
        do {
            try await fetchCurrentTab(reset: reset)
        } catch {
            errorMessage = error.localizedDescription
        }
        loading = false
    }

    private func fetchCurrentTab(reset: Bool) async throws {
        switch tab {
        case .reply:
            let data = try await api.replyFeed(cursor: replyCursor)
            let items = data.items ?? []
            if reset { replyItems = items } else {
                let existing = Set(replyItems.map { $0.id })
                replyItems.append(contentsOf: items.filter { !existing.contains($0.id) })
            }
            replyCursor = data.cursor
            hasMore = !(data.cursor?.isEnd?.value ?? false) && !items.isEmpty
        case .at:
            let data = try await api.atFeed(cursor: atCursor)
            let items = data.items ?? []
            if reset { atItems = items } else {
                let existing = Set(atItems.map { $0.id })
                atItems.append(contentsOf: items.filter { !existing.contains($0.id) })
            }
            atCursor = data.cursor
            hasMore = !(data.cursor?.isEnd?.value ?? false) && !items.isEmpty
        case .like:
            let bucket = try await api.likeFeed(cursor: likeCursor)
            let items = bucket.items ?? []
            if reset { likeItems = items } else {
                let existing = Set(likeItems.map { $0.id })
                likeItems.append(contentsOf: items.filter { !existing.contains($0.id) })
            }
            likeCursor = bucket.cursor
            hasMore = !(bucket.cursor?.isEnd?.value ?? false) && !items.isEmpty
        case .system:
            let items = try await api.systemNotices(cursor: systemCursor)
            if reset { systemItems = items } else {
                let existing = Set(systemItems.map { $0.id })
                systemItems.append(contentsOf: items.filter { !existing.contains($0.id) })
            }
            systemCursor = items.last?.cursor?.value
            hasMore = items.count >= 20
        }
    }

    func deleteReply(_ item: MessageFeedReplyItem) async {
        do {
            _ = try await api.deleteMessageFeedItem(type: 0, id: item.id)
            replyItems.removeAll { $0.id == item.id }
        } catch { errorMessage = error.localizedDescription }
    }

    func deleteAt(_ item: MessageFeedAtItem) async {
        do {
            _ = try await api.deleteMessageFeedItem(type: 0, id: item.id)
            atItems.removeAll { $0.id == item.id }
        } catch { errorMessage = error.localizedDescription }
    }

    func deleteLike(_ item: MessageFeedLikeItem) async {
        do {
            _ = try await api.deleteMessageFeedItem(type: 1, id: item.id)
            likeItems.removeAll { $0.id == item.id }
        } catch { errorMessage = error.localizedDescription }
    }

    func toggleLikeNotice(_ item: MessageFeedLikeItem) async {
        let state = (item.noticeState?.value ?? 0) == 0 ? 1 : 0
        do {
            _ = try await api.setMessageFeedNotice(id: item.id, noticeState: state)
            likeItems = likeItems.map { current in
                guard current.id == item.id else { return current }
                return MessageFeedLikeItem(itemId: current.itemId, users: current.users, item: current.item, counts: current.counts, likeTime: current.likeTime, noticeState: FlexibleInt(state))
            }
        } catch { errorMessage = error.localizedDescription }
    }

    func timeText(_ ts: Int?) -> String {
        guard let ts, ts > 0 else { return "" }
        let formatter = DateFormatter()
        formatter.dateFormat = "MM-dd HH:mm"
        return formatter.string(from: Date(timeIntervalSince1970: TimeInterval(ts)))
    }
}

/// 消息中心（适配上游 MessageCenterScreen：回复我的/@我的/收到的赞/系统通知）
struct MessageCenterSheet: View {
    let api: BiliAPI
    @StateObject private var model: MessageCenterModel
    @State private var query = ""
    @Environment(\.dismiss) private var dismiss

    private var trimmedQuery: String { query.trimmingCharacters(in: .whitespacesAndNewlines) }

    private func matchesQuery(_ values: [String?]) -> Bool {
        let q = trimmedQuery
        guard !q.isEmpty else { return true }
        return values.contains { ($0 ?? "").localizedCaseInsensitiveContains(q) }
    }

    private var filteredReplies: [MessageFeedReplyItem] {
        model.replyItems.filter { matchesQuery([$0.user?.nickname, $0.item?.targetReplyContent, $0.item?.sourceContent, $0.item?.title]) }
    }

    private var filteredAts: [MessageFeedAtItem] {
        model.atItems.filter { matchesQuery([$0.user?.nickname, $0.item?.sourceContent, $0.item?.title]) }
    }

    private var filteredLikes: [MessageFeedLikeItem] {
        model.likeItems.filter { matchesQuery(($0.users ?? []).map { $0.nickname } + [$0.item?.title]) }
    }

    private var filteredSystems: [SystemNoticeItem] {
        model.systemItems.filter { matchesQuery([$0.title, $0.content, $0.timeAt]) }
    }

    private var filteredHasContent: Bool {
        switch model.tab {
        case .reply: return !filteredReplies.isEmpty
        case .at: return !filteredAts.isEmpty
        case .like: return !filteredLikes.isEmpty
        case .system: return !filteredSystems.isEmpty
        }
    }

    init(api: BiliAPI) {
        self.api = api
        _model = StateObject(wrappedValue: MessageCenterModel(api: api))
    }

    var body: some View {
        NavigationStack {
            VStack(spacing: 0) {
                Picker("消息分类", selection: $model.tab) {
                    ForEach(MessageCenterTab.allCases) { tab in
                        Text(tab.title).tag(tab)
                    }
                }
                .pickerStyle(.segmented)
                .padding(.horizontal, 16)
                .padding(.vertical, 10)
                .onChange(of: model.tab) { _, _ in Task { await model.load(reset: true) } }
                ScrollView {
                    LazyVStack(spacing: 8) {
                        listContent
                        if model.loading { ProgressView().tint(BiliPalette.rose).padding(.vertical, 8) }
                        if model.hasMore && model.hasContent && !model.loading {
                            Button("加载更多") { Task { await model.load() } }
                                .font(.caption.weight(.semibold))
                                .foregroundStyle(BiliPalette.sky)
                                .padding(.vertical, 8)
                        }
                        if let error = model.errorMessage, model.hasContent {
                            Text(error).font(.caption2).foregroundStyle(.secondary)
                        }
                    }
                    .padding(14)
                }
            }
            .navigationTitle("消息中心")
            .navigationBarTitleDisplayMode(.inline)
            .searchable(text: $query, prompt: "搜索消息")
            .toolbar { ToolbarItem(placement: .topBarTrailing) { Button("完成") { dismiss() } } }
            .task {
                await model.loadUnread()
                if !model.hasContent && !model.loading { await model.load(reset: true) }
            }
        }
    }

    @ViewBuilder
    private var listContent: some View {
        if model.loading && !model.hasContent {
            ProgressView().tint(BiliPalette.rose).padding(.top, 60)
        } else if let error = model.errorMessage, !model.hasContent {
            FeedStateView(message: error) { Task { await model.load(reset: true) } }
        } else if !model.hasContent {
            FeedStateView(message: "暂无消息", retry: nil)
        } else if !trimmedQuery.isEmpty && !filteredHasContent {
            FeedStateView(message: "没有匹配的消息", retry: nil)
        } else {
            switch model.tab {
            case .reply: replyList
            case .at: atList
            case .like: likeList
            case .system: systemList
            }
        }
    }

    private var replyList: some View {
        ForEach(filteredReplies) { item in
            replyRow(item)
                .contextMenu {
                    Button(role: .destructive) { Task { await model.deleteReply(item) } } label: { Label("删除", systemImage: "trash") }
                }
        }
    }

    private func replyRow(_ item: MessageFeedReplyItem) -> some View {
        let name = item.user?.nickname ?? "用户"
        let reply = item.item?.targetReplyContent ?? ""
        let source = item.item?.sourceContent ?? ""
        let title = item.item?.title ?? ""
        return messageRow(avatar: item.user?.avatar, name: name, action: "回复了我", body: reply.isEmpty ? source : reply, title: title, time: model.timeText(item.replyTime?.value), bvid: Self.extractBV(item.item?.uri) ?? Self.extractBV(item.item?.nativeUri))
    }

    private var atList: some View {
        ForEach(filteredAts) { item in
            atRow(item)
                .contextMenu {
                    Button(role: .destructive) { Task { await model.deleteAt(item) } } label: { Label("删除", systemImage: "trash") }
                }
        }
    }

    private func atRow(_ item: MessageFeedAtItem) -> some View {
        let name = item.user?.nickname ?? "用户"
        let content = item.item?.sourceContent ?? ""
        let title = item.item?.title ?? ""
        return messageRow(avatar: item.user?.avatar, name: name, action: "@了我", body: content, title: title, time: model.timeText(item.atTime?.value), bvid: Self.extractBV(item.item?.uri) ?? Self.extractBV(item.item?.nativeUri))
    }

    private var likeList: some View {
        ForEach(filteredLikes) { item in
            likeRow(item)
                .contextMenu {
                    Button { Task { await model.toggleLikeNotice(item) } } label: { Label((item.noticeState?.value ?? 0) == 0 ? "接收该动态消息" : "不再接收该动态消息", systemImage: "bell") }
                    Button(role: .destructive) { Task { await model.deleteLike(item) } } label: { Label("删除", systemImage: "trash") }
                }
        }
    }

    private func likeRow(_ item: MessageFeedLikeItem) -> some View {
        let first = item.users?.first
        let name = first?.nickname ?? "用户"
        let total = item.counts?.value ?? item.users?.count ?? 0
        let action = total > 1 ? "等 \(total) 人赞了" : "赞了"
        let title = item.item?.title ?? ""
        return messageRow(avatar: first?.avatar, name: name, action: action, body: "", title: title, time: model.timeText(item.likeTime?.value), bvid: Self.extractBV(item.item?.uri) ?? Self.extractBV(item.item?.nativeUri))
    }

    private var systemList: some View {
        ForEach(filteredSystems) { item in
            VStack(alignment: .leading, spacing: 6) {
                Text(item.title ?? "系统通知").font(.subheadline.weight(.semibold))
                Text(item.content).font(.footnote).foregroundStyle(.secondary).lineLimit(4)
                Text(item.timeAt ?? "").font(.caption2).foregroundStyle(.secondary)
            }
            .padding(12)
            .frame(maxWidth: .infinity, alignment: .leading)
            .glassSurface(radius: 14)
        }
    }

    static func extractBV(_ text: String?) -> String? {
        guard let text, let range = text.range(of: "BV[0-9A-Za-z]{10}", options: .regularExpression) else { return nil }
        return String(text[range])
    }

    @ViewBuilder
    private func messageRow(avatar: String?, name: String, action: String, body: String, title: String, time: String, bvid: String? = nil) -> some View {
        if let bvid, !bvid.isEmpty {
            NavigationLink {
                VideoDetailView(bvid: bvid, api: api, vault: api.vault)
            } label: {
                messageRowContent(avatar: avatar, name: name, action: action, body: body, title: title, time: time)
            }
            .buttonStyle(.plain)
        } else {
            messageRowContent(avatar: avatar, name: name, action: action, body: body, title: title, time: time)
        }
    }

    private func messageRowContent(avatar: String?, name: String, action: String, body: String, title: String, time: String) -> some View {
        HStack(alignment: .top, spacing: 10) {
            AsyncImage(url: URL(string: avatar ?? "")) { phase in
                if case .success(let img) = phase { img.resizable().scaledToFill() }
                else { Circle().fill(BiliPalette.brandGradient) }
            }
            .frame(width: 40, height: 40)
            .clipShape(Circle())
            VStack(alignment: .leading, spacing: 4) {
                HStack(spacing: 6) {
                    Text(name).font(.subheadline.weight(.semibold)).lineLimit(1)
                    Text(action).font(.caption).foregroundStyle(BiliPalette.rose)
                    Spacer()
                    Text(time).font(.caption2).foregroundStyle(.secondary)
                }
                if !body.isEmpty {
                    Text(body).font(.footnote).lineLimit(3)
                }
                if !title.isEmpty {
                    Text(title).font(.caption2).foregroundStyle(.secondary).lineLimit(2)
                }
            }
        }
        .padding(12)
        .glassSurface(radius: 14)
    }
}
