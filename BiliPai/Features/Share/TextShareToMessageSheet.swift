import SwiftUI

@MainActor
final class TextShareToMessageModel: ObservableObject {
    @Published private(set) var targets: [MessageShareTarget] = []
    @Published private(set) var loading = false
    @Published private(set) var sending = false
    @Published private(set) var errorMessage: String?
    @Published private(set) var status: String?
    @Published var selected: Set<Int64> = []
    private let api: BiliAPI
    private let vault: CredentialVault
    private let content: String

    init(api: BiliAPI, vault: CredentialVault, content: String) {
        self.api = api
        self.vault = vault
        self.content = content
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
        let text = content.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !text.isEmpty else { errorMessage = "分享内容为空"; return }
        sending = true
        errorMessage = nil
        status = nil
        let pending = selected
        var success = 0
        var failed = 0
        var lastError: String?
        for mid in pending {
            do {
                _ = try await api.imSend(talkerID: Int(mid), text: text)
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

/// 通用文字链接分享到私信弹窗（专栏/评论等）
struct TextShareToMessageSheet: View {
    let api: BiliAPI
    let vault: CredentialVault
    let title: String
    let content: String
    @StateObject private var model: TextShareToMessageModel
    @Environment(\.dismiss) private var dismiss

    init(api: BiliAPI, vault: CredentialVault, title: String, content: String) {
        self.api = api
        self.vault = vault
        self.title = title
        self.content = content
        _model = StateObject(wrappedValue: TextShareToMessageModel(api: api, vault: vault, content: content))
    }

    var body: some View {
        NavigationStack {
            List {
                Section("分享内容") {
                    Text(content).font(.footnote).lineLimit(4)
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
                if let error = model.errorMessage { Section { Text(error).font(.caption).foregroundStyle(.orange) } }
                if let status = model.status { Section { Text(status).font(.caption).foregroundStyle(BiliPalette.sky) } }
            }
            .navigationTitle(title)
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
