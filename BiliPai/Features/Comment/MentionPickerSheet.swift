import SwiftUI

struct MentionSearchUser: Codable, Identifiable {
    var id: Int { uid?.value ?? 0 }
    let uid: FlexibleInt?
    let name: String?
    let face: String?
    let fans: FlexibleInt?
    let officialVerifyType: FlexibleInt?
}

struct MentionSearchGroup: Codable, Identifiable {
    var id: String { "\(groupName ?? "")-\(groupType?.value ?? 0)" }
    let groupName: String?
    let groupType: FlexibleInt?
    let items: [MentionSearchUser]?
}

struct MentionSearchData: Codable {
    let groups: [MentionSearchGroup]?
}

extension BiliAPI {
    /// 评论/动态 @ 提及用户搜索（上游 searchMentionUsers / x/polymer/web-dynamic/v1/mention/search）
    func searchMentionUsers(keyword: String) async throws -> [MentionSearchGroup] {
        let data: MentionSearchData = try await transport.request("/x/polymer/web-dynamic/v1/mention/search", params: [
            ("keyword", keyword), ("web_location", "333.1365")
        ])
        return data.groups ?? []
    }
}

struct MentionPickerSheet: View {
    let api: BiliAPI
    let onPick: (String) -> Void
    @State private var query = ""
    @State private var groups: [MentionSearchGroup] = []
    @State private var loading = false
    @State private var errorMessage: String?
    @Environment(\.dismiss) private var dismiss

    var body: some View {
        NavigationStack {
            List {
                if loading && groups.isEmpty {
                    HStack(spacing: 8) { ProgressView(); Text("搜索中…").font(.caption) }
                } else if let error = errorMessage, groups.isEmpty {
                    FeedStateView(message: error) { Task { await search() } }
                } else if groups.isEmpty {
                    Text(query.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty ? "输入昵称搜索用户" : "没有找到匹配的用户")
                        .font(.caption).foregroundStyle(.secondary)
                } else {
                    ForEach(groups) { group in
                        Section(group.groupName ?? "用户") {
                            ForEach(group.items ?? []) { user in
                                if let name = user.name, !name.isEmpty {
                                    Button {
                                        onPick(name)
                                        dismiss()
                                    } label: {
                                        HStack(spacing: 10) {
                                            AsyncImage(url: URL(string: user.face ?? "")) { phase in
                                                if case .success(let img) = phase { img.resizable().scaledToFill() }
                                                else { Circle().fill(BiliPalette.brandGradient) }
                                            }
                                            .frame(width: 34, height: 34).clipShape(Circle())
                                            VStack(alignment: .leading, spacing: 2) {
                                                Text(name).font(.subheadline.weight(.semibold))
                                                if let fans = user.fans?.value, fans > 0 {
                                                    Text("粉丝 \(fans)").font(.caption2).foregroundStyle(.secondary)
                                                }
                                            }
                                            Spacer()
                                            Image(systemName: "at").foregroundStyle(BiliPalette.rose)
                                        }
                                    }
                                    .buttonStyle(.plain)
                                }
                            }
                        }
                    }
                }
            }
            .navigationTitle("提及用户")
            .navigationBarTitleDisplayMode(.inline)
            .searchable(text: $query, prompt: "搜索昵称")
            .toolbar { ToolbarItem(placement: .topBarTrailing) { Button("取消") { dismiss() } } }
            .task(id: query) {
                try? await Task.sleep(nanoseconds: 300_000_000)
                if Task.isCancelled { return }
                await search()
            }
        }
    }

    @MainActor
    private func search() async {
        let q = query.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !q.isEmpty else { groups = []; errorMessage = nil; return }
        loading = true
        errorMessage = nil
        do { groups = try await api.searchMentionUsers(keyword: q) }
        catch { errorMessage = error.localizedDescription }
        loading = false
    }
}
