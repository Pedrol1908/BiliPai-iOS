import SwiftUI

@MainActor
final class DynamicShareToMessageModel: ObservableObject {
    @Published private(set) var targets: [MessageShareTarget] = []
    @Published private(set) var loading = false
    @Published private(set) var loaded = false
    @Published private(set) var sending = false
    @Published private(set) var errorMessage: String?
    @Published private(set) var status: String?
    @Published var selected: Set<Int64> = []
    private let api: BiliAPI
    private let vault: CredentialVault
    private let entry: DynamicEntry

    init(api: BiliAPI, vault: CredentialVault, entry: DynamicEntry) {
        self.api = api
        self.vault = vault
        self.entry = entry
    }

    var isLoggedIn: Bool { vault.isLoggedIn }

    func load() async {
        guard !loading else { return }
        guard isLoggedIn else { errorMessage = "请先登录后再分享到私信"; return }
        loading = true
        errorMessage = nil
        do {
            targets = try await api.messageShareTargets(size: 10)
            loaded = true
        } catch {
            errorMessage = Self.describe(error)
        }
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
        let content = BiliAPI.dynamicShareCardContent(for: entry)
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
                lastError = Self.describe(error)
            }
        }
        if failed == 0 {
            status = "已发送给 \(success) 位好友"
        } else {
            status = "已发送 \(success) 人，\(failed) 人失败" + (lastError.map { "：\($0)" } ?? "")
        }
        sending = false
    }

    static func describe(_ error: Error) -> String {
        let message = error.localizedDescription
        if message.contains("-101") { return "登录已过期，请重新登录" }
        if message.contains("-352") { return "请求被风控拦截（-352），请稍后重试" }
        if message.contains("-403") { return "无权执行该操作（-403）" }
        return message
    }
}

/// 分享动态给站内好友（适配上游 DynamicShareToMessageDialog / ContentMessageShareSheet / MessageShareGrpcRepository）
struct DynamicShareToMessageSheet: View {
    let entry: DynamicEntry
    let api: BiliAPI
    let vault: CredentialVault
    @StateObject private var model: DynamicShareToMessageModel
    @Environment(\.dismiss) private var dismiss

    init(entry: DynamicEntry, api: BiliAPI, vault: CredentialVault) {
        self.entry = entry
        self.api = api
        self.vault = vault
        _model = StateObject(wrappedValue: DynamicShareToMessageModel(api: api, vault: vault, entry: entry))
    }

    private var previewText: String {
        let parsed = DynamicModel.parseCard(entry.card)
        return parsed.text.isEmpty ? "动态" : parsed.text
    }

    var body: some View {
        NavigationStack {
            List {
                Section("分享内容") {
                    VStack(alignment: .leading, spacing: 6) {
                        HStack(spacing: 8) {
                            AsyncImage(url: URL(string: entry.displayUser?.face ?? "")) { phase in
                                if case .success(let img) = phase { img.resizable().scaledToFill() }
                                else { Circle().fill(BiliPalette.brandGradient) }
                            }
                            .frame(width: 28, height: 28)
                            .clipShape(Circle())
                            Text(entry.displayUser?.uname ?? "UP主").font(.caption.weight(.semibold))
                        }
                        Text(previewText).font(.subheadline).lineLimit(3)
                    }
                    .padding(.vertical, 4)
                }
                Section("最近联系人") {
                    if model.loading && model.targets.isEmpty {
                        ProgressView().tint(BiliPalette.rose)
                    } else if let error = model.errorMessage, model.targets.isEmpty {
                        VStack(alignment: .leading, spacing: 8) {
                            Text(error).font(.footnote).foregroundStyle(.secondary)
                            Button("重试") { Task { await model.load() } }.font(.caption.weight(.semibold))
                        }
                    } else if model.loaded && model.targets.isEmpty {
                        Text("暂无最近联系人").font(.footnote).foregroundStyle(.secondary)
                    } else {
                        ForEach(model.targets) { target in
                            Button { model.toggle(target) } label: { targetRow(target) }
                                .buttonStyle(.plain)
                        }
                    }
                }
                if let status = model.status {
                    Section {
                        Text(status).font(.footnote.weight(.semibold)).foregroundStyle(BiliPalette.rose)
                    }
                }
                Section {
                    Button {
                        Task { await model.send() }
                    } label: {
                        HStack {
                            if model.sending { ProgressView().tint(.white) }
                            Text(model.sending ? "发送中…" : "发送给 \(model.selected.count) 位好友")
                                .font(.subheadline.weight(.semibold))
                        }
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 6)
                    }
                    .buttonStyle(.borderedProminent)
                    .tint(BiliPalette.rose)
                    .disabled(model.selected.isEmpty || model.sending || !model.isLoggedIn)
                    if !model.isLoggedIn {
                        Text("请先登录后再分享到私信").font(.caption).foregroundStyle(.secondary)
                    }
                }
            }
            .navigationTitle("分享到私信")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar { ToolbarItem(placement: .topBarTrailing) { Button("完成") { dismiss() } } }
            .task {
                if !model.loaded && !model.loading { await model.load() }
            }
        }
    }

    private func targetRow(_ target: MessageShareTarget) -> some View {
        HStack(spacing: 12) {
            AsyncImage(url: URL(string: target.avatarUrl)) { phase in
                if case .success(let img) = phase { img.resizable().scaledToFill() }
                else { Circle().fill(BiliPalette.brandGradient) }
            }
            .frame(width: 40, height: 40)
            .clipShape(Circle())
            Text(target.name.isEmpty ? "用户 \(target.mid)" : target.name).font(.subheadline.weight(.medium))
            Spacer()
            Image(systemName: model.selected.contains(target.mid) ? "checkmark.circle.fill" : "circle")
                .foregroundStyle(model.selected.contains(target.mid) ? BiliPalette.rose : .secondary)
        }
        .contentShape(Rectangle())
    }
}
