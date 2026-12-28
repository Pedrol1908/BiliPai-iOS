import SwiftUI

@MainActor
final class DynamicReactionModel: ObservableObject {
    @Published private(set) var users: [DynamicReactionUser] = []
    @Published private(set) var title = "点赞与转发"
    @Published private(set) var loading = false
    @Published private(set) var loaded = false
    @Published private(set) var errorMessage: String?
    @Published private(set) var hasMore = true
    private var offset = ""
    private let api: BiliAPI
    private let entry: DynamicEntry

    init(api: BiliAPI, entry: DynamicEntry) {
        self.api = api
        self.entry = entry
    }

    func load(reset: Bool = false) async {
        if loading { return }
        if reset {
            offset = ""
            users = []
            hasMore = true
            loaded = false
        }
        guard hasMore || reset else { return }
        loading = true
        errorMessage = nil
        do {
            let page = try await api.dynamicReactions(entry: entry, offset: offset)
            var seen = Set(users.map { $0.id })
            for user in page.users where !seen.contains(user.id) {
                users.append(user)
                seen.insert(user.id)
            }
            let nextOffset = page.offset
            hasMore = page.hasMore && !nextOffset.isEmpty && nextOffset != offset
            offset = nextOffset
            loaded = true
            if !page.title.isEmpty { title = page.title }
        } catch {
            errorMessage = Self.describe(error)
        }
        loading = false
    }

    static func describe(_ error: Error) -> String {
        let message = error.localizedDescription
        if message.contains("-101") { return "登录已过期，请重新登录" }
        if message.contains("-352") { return "请求被风控拦截（-352），请稍后重试" }
        if message.contains("-403") { return "无权查看该动态的互动（-403）" }
        return message
    }
}

/// 动态点赞与转发互动列表（适配上游 DynamicReactionSheet / DynamicReactionApi）
struct DynamicReactionSheet: View {
    let entry: DynamicEntry
    let api: BiliAPI
    let vault: CredentialVault
    @StateObject private var model: DynamicReactionModel
    @Environment(\.dismiss) private var dismiss

    init(entry: DynamicEntry, api: BiliAPI, vault: CredentialVault) {
        self.entry = entry
        self.api = api
        self.vault = vault
        _model = StateObject(wrappedValue: DynamicReactionModel(api: api, entry: entry))
    }

    var body: some View {
        NavigationStack {
            ScrollView {
                LazyVStack(spacing: 0) {
                    ForEach(model.users) { user in
                        NavigationLink {
                            SpaceScreen(mid: Int(user.mid), api: api, vault: vault)
                        } label: {
                            userRow(user)
                        }
                        .buttonStyle(.plain)
                        .onAppear {
                            if user.id == model.users.last?.id {
                                Task { await model.load() }
                            }
                        }
                    }
                    footer
                }
                .padding(.horizontal, 16)
            }
            .navigationTitle(model.title)
            .navigationBarTitleDisplayMode(.inline)
            .toolbar { ToolbarItem(placement: .topBarTrailing) { Button("完成") { dismiss() } } }
            .task {
                if !model.loaded && !model.loading { await model.load(reset: true) }
            }
        }
    }

    @ViewBuilder
    private var footer: some View {
        if model.loading && model.users.isEmpty {
            ProgressView().tint(BiliPalette.rose).padding(.top, 60)
        } else if let error = model.errorMessage, model.users.isEmpty {
            FeedStateView(message: error) { Task { await model.load(reset: true) } }
        } else if model.loaded && model.users.isEmpty {
            FeedStateView(message: "还没有人点赞或转发", retry: nil)
        } else if model.loading {
            ProgressView().tint(BiliPalette.rose).padding(.vertical, 14)
        } else if let error = model.errorMessage {
            VStack(spacing: 6) {
                Text(error).font(.caption2).foregroundStyle(.secondary).multilineTextAlignment(.center)
                Button("重试") { Task { await model.load() } }.font(.caption.weight(.semibold))
            }
            .padding(.vertical, 12)
        }
    }

    private func userRow(_ user: DynamicReactionUser) -> some View {
        HStack(spacing: 12) {
            AsyncImage(url: URL(string: user.face)) { phase in
                if case .success(let img) = phase { img.resizable().scaledToFill() }
                else { Circle().fill(BiliPalette.brandGradient) }
            }
            .frame(width: 44, height: 44)
            .clipShape(Circle())
            VStack(alignment: .leading, spacing: 3) {
                Text(user.name.isEmpty ? "用户 \(user.mid)" : user.name)
                    .font(.subheadline.weight(.semibold))
                    .lineLimit(1)
                if !user.action.isEmpty {
                    Text(user.action).font(.caption).foregroundStyle(.secondary).lineLimit(1)
                }
            }
            Spacer()
            Image(systemName: "chevron.right").font(.caption2).foregroundStyle(.secondary)
        }
        .padding(.vertical, 10)
        .contentShape(Rectangle())
    }
}