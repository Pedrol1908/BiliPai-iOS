import SwiftUI

@MainActor
final class FollowListModel: ObservableObject {
    @Published private(set) var users: [RelationUser] = []
    @Published private(set) var loading = false
    @Published private(set) var errorMessage: String?
    @Published private(set) var followingIDs: Set<Int> = []
    private let api: BiliAPI
    private let mid: Int
    let mode: Int

    init(api: BiliAPI, mid: Int, mode: Int) {
        self.api = api
        self.mid = mid
        self.mode = mode
    }

    func load() async {
        loading = true
        errorMessage = nil
        do {
            users = mode == 0 ? try await api.followings(mid: mid) : try await api.followers(mid: mid)
        } catch {
            errorMessage = error.localizedDescription
        }
        loading = false
    }

    func toggleFollow(_ user: RelationUser) async {
        guard let id = user.mid?.value else { return }
        let follow = !followingIDs.contains(id)
        do {
            _ = try await api.modifyRelation(fid: id, follow: follow)
            if follow { followingIDs.insert(id) } else { followingIDs.remove(id) }
        } catch {
            errorMessage = error.localizedDescription
        }
    }
}

struct FollowListView: View {
    let api: BiliAPI
    let vault: CredentialVault
    let mid: Int
    let mode: Int
    @StateObject private var model: FollowListModel
    @State private var query = ""

    private var filteredUsers: [RelationUser] {
        let q = query.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !q.isEmpty else { return model.users }
        return model.users.filter { user in
            (user.uname ?? "").localizedCaseInsensitiveContains(q)
                || (user.sign ?? "").localizedCaseInsensitiveContains(q)
                || (user.official?.title ?? "").localizedCaseInsensitiveContains(q)
        }
    }

    init(api: BiliAPI, vault: CredentialVault, mid: Int, mode: Int) {
        self.api = api
        self.vault = vault
        self.mid = mid
        self.mode = mode
        _model = StateObject(wrappedValue: FollowListModel(api: api, mid: mid, mode: mode))
    }

    var body: some View {
        List {
            if let error = model.errorMessage {
                FeedStateView(message: error) { Task { await model.load() } }
                .listRowSeparator(.hidden)
            } else if filteredUsers.isEmpty && !query.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty {
                Text("没有匹配的用户").font(.footnote).foregroundStyle(.secondary).listRowSeparator(.hidden)
            } else {
                ForEach(filteredUsers) { user in
                    HStack(spacing: 10) {
                        AsyncImage(url: URL(string: user.face ?? "")) { phase in
                            if case .success(let img) = phase { img.resizable().scaledToFill() }
                            else { Circle().fill(BiliPalette.brandGradient) }
                        }
                        .frame(width: 42, height: 42)
                        .clipShape(Circle())
                        VStack(alignment: .leading, spacing: 3) {
                            Text(user.uname ?? "用户").font(.subheadline.weight(.semibold))
                            Text(user.official?.title ?? user.sign ?? "").font(.caption).foregroundStyle(.secondary).lineLimit(1)
                        }
                        Spacer()
                        if vault.isLoggedIn, let id = user.mid?.value {
                            Button(model.followingIDs.contains(id) ? "已关注" : "关注") {
                                Task { await model.toggleFollow(user) }
                            }
                            .buttonStyle(.bordered)
                            .tint(model.followingIDs.contains(id) ? .secondary : BiliPalette.rose)
                            .font(.caption)
                        }
                    }
                    .listRowSeparator(.hidden)
                }
            }
        }
        .listStyle(.plain)
        .searchable(text: $query, prompt: "搜索用户")
        .navigationTitle(mode == 0 ? "关注" : "粉丝")
        .refreshable { await model.load() }
        .task { await model.load() }
    }
}