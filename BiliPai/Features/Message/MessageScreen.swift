import SwiftUI
import PhotosUI
import UIKit

@MainActor
final class MessageModel: ObservableObject {
    @Published private(set) var sessions: [IMSession] = []
    @Published private(set) var messages: [IMMessage] = []
    @Published var activeSession: IMSession?
    @Published var draft = "" { didSet { saveDraft() } }
    @Published private(set) var loading = false
    @Published private(set) var errorMessage: String?
    @Published private(set) var sendingImage = false
    private let api: BiliAPI
    private let vault: CredentialVault

    init(api: BiliAPI, vault: CredentialVault) {
        self.api = api
        self.vault = vault
    }

    func loadSessions() async {
        guard vault.isLoggedIn else { return }
        loading = true
        do { sessions = try await api.imSessions() }
        catch { errorMessage = error.localizedDescription }
        loading = false
    }

    /// 移除会话（上游 removeSession）
    func removeSession(_ session: IMSession) async {
        guard let talker = session.talkerId?.value else { return }
        errorMessage = nil
        do {
            _ = try await api.imRemoveSession(talkerID: talker)
            sessions.removeAll { $0.id == session.id }
            if activeSession?.id == session.id { activeSession = nil }
        } catch { errorMessage = error.localizedDescription }
    }

    /// 置顶/取消置顶会话（上游 setTop）
    func toggleTop(_ session: IMSession) async {
        guard let talker = session.talkerId?.value else { return }
        let opType = (session.isTop?.value == 1) ? 1 : 0
        errorMessage = nil
        do {
            _ = try await api.imSetTop(talkerID: talker, opType: opType)
            await loadSessions()
        } catch { errorMessage = error.localizedDescription }
    }

    private var draftKey: String? {
        guard let talker = activeSession?.talkerId?.value else { return nil }
        return "bilipai.im.draft.\(talker)"
    }

    private func saveDraft() {
        guard let key = draftKey else { return }
        let trimmed = draft.trimmingCharacters(in: .whitespacesAndNewlines)
        if trimmed.isEmpty { UserDefaults.standard.removeObject(forKey: key) }
        else { UserDefaults.standard.set(draft, forKey: key) }
    }

    private func loadDraft() {
        guard let key = draftKey else { draft = ""; return }
        draft = UserDefaults.standard.string(forKey: key) ?? ""
    }

    func open(_ session: IMSession) async {
        activeSession = session
        loadDraft()
        guard let talker = session.talkerId?.value else { return }
        do {
            messages = try await api.imMessages(talkerID: talker)
            if let lastSeq = messages.compactMap({ $0.msgSeqno?.value }).max(), lastSeq > 0 {
                _ = try? await api.imMarkRead(talkerID: talker, ackSeqno: lastSeq)
            }
        } catch { errorMessage = error.localizedDescription }
    }

    /// 撤回自己的消息（上游 withdrawMessage）
    func withdraw(_ msg: IMMessage) async {
        guard let talker = activeSession?.talkerId?.value, let key = msg.msgKey?.value, key > 0 else {
            errorMessage = "该消息暂不支持撤回"
            return
        }
        errorMessage = nil
        do {
            _ = try await api.imWithdrawMessage(talkerID: talker, msgKey: key)
            messages = try await api.imMessages(talkerID: talker)
        } catch {
            errorMessage = error.localizedDescription
        }
    }

    func send() async {
        let text = draft.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !text.isEmpty, let talker = activeSession?.talkerId?.value else { return }
        errorMessage = nil
        do {
            _ = try await api.imSend(talkerID: talker, text: text)
            draft = ""
            messages = try await api.imMessages(talkerID: talker)
        } catch {
            errorMessage = error.localizedDescription
        }
    }

    /// 发送图片私信（上传 upload_bfs biz=im 后以 msg_type=2 发送）
    func sendImage(_ image: UIImage) async {
        guard let talker = activeSession?.talkerId?.value else { return }
        guard vault.isLoggedIn else { errorMessage = "请先登录后再发送图片"; return }
        guard !sendingImage else { return }
        sendingImage = true
        errorMessage = nil
        defer { sendingImage = false }
        do {
            guard let data = image.jpegData(compressionQuality: 0.85) else {
                errorMessage = "图片编码失败"
                return
            }
            let uploaded = try await api.imUploadImage(data: data, fileName: "message_\(Int(Date().timeIntervalSince1970)).jpg", mimeType: "image/jpeg")
            _ = try await api.imSendImage(talkerID: talker, image: uploaded, imageType: "jpeg")
            messages = try await api.imMessages(talkerID: talker)
        } catch {
            errorMessage = error.localizedDescription
        }
    }
}

struct MessageScreen: View {
    let api: BiliAPI
    let vault: CredentialVault
    @StateObject private var model: MessageModel
    @State private var showCenter = false
    @State private var pickerItem: PhotosPickerItem?
    @State private var query = ""
    @State private var previewImage: DynamicImagePreviewItem?

    private var filteredSessions: [IMSession] {
        let q = query.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !q.isEmpty else { return model.sessions }
        return model.sessions.filter { session in
            (session.accountInfo?.name ?? "").localizedCaseInsensitiveContains(q)
                || (session.lastMsg?.content ?? "").localizedCaseInsensitiveContains(q)
        }
    }

    init(api: BiliAPI, vault: CredentialVault) {
        self.api = api
        self.vault = vault
        _model = StateObject(wrappedValue: MessageModel(api: api, vault: vault))
    }

    var body: some View {
        NavigationStack {
            Group {
                if !vault.isLoggedIn {
                    FeedStateView(message: "登录后查看私信会话", retry: nil)
                } else if let error = model.errorMessage, model.sessions.isEmpty {
                    FeedStateView(message: error) { Task { await model.loadSessions() } }
                } else {
                    List(filteredSessions) { session in
                        Button {
                            Task { await model.open(session) }
                        } label: {
                            HStack(spacing: 10) {
                                AsyncImage(url: URL(string: session.accountInfo?.face ?? "")) { phase in
                                    if case .success(let img) = phase { img.resizable().scaledToFill() }
                                    else { Circle().fill(BiliPalette.brandGradient) }
                                }
                                .frame(width: 44, height: 44)
                                .clipShape(Circle())
                                VStack(alignment: .leading, spacing: 4) {
                                    Text(session.accountInfo?.name ?? "会话").font(.subheadline.weight(.semibold))
                                    Text(session.lastMsg?.content ?? "").font(.caption).foregroundStyle(.secondary).lineLimit(1)
                                }
                                Spacer()
                                if session.isTop?.value == 1 {
                                    Image(systemName: "pin.fill").font(.caption2).foregroundStyle(BiliPalette.rose)
                                }
                                if let unread = session.unreadCount?.value, unread > 0 {
                                    PillTag(text: "\(unread)", tint: BiliPalette.rose)
                                }
                            }
                        }
                        .buttonStyle(.plain)
                        .contextMenu {
                            Button {
                                Task { await model.toggleTop(session) }
                            } label: {
                                Label(session.isTop?.value == 1 ? "取消置顶" : "置顶会话", systemImage: session.isTop?.value == 1 ? "pin.slash" : "pin")
                            }
                            Button(role: .destructive) {
                                Task { await model.removeSession(session) }
                            } label: {
                                Label("移除会话", systemImage: "trash")
                            }
                        }
                    }
                    .listStyle(.plain)
                }
            }
            .navigationTitle("消息")
            .searchable(text: $query, prompt: "搜索会话")
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    Button {
                        showCenter = true
                    } label: {
                        Label("消息中心", systemImage: "bell")
                    }
                }
            }
            .sheet(isPresented: $showCenter) {
                MessageCenterSheet(api: api)
            }
            .refreshable { await model.loadSessions() }
            .task { await model.loadSessions() }
            .navigationDestination(item: $model.activeSession) { session in
                chatView(session)
            }
        }
    }

    private func chatView(_ session: IMSession) -> some View {
        VStack {
            ScrollView {
                LazyVStack(alignment: .leading, spacing: 10) {
                    ForEach(model.messages) { msg in
                        let mine = msg.senderUid?.value == vault.profile?.mid
                        HStack {
                            if mine { Spacer() }
                            if let url = Self.imageURL(from: msg) {
                                Button {
                                    previewImage = DynamicImagePreviewItem(url: url)
                                } label: {
                                    AsyncImage(url: URL(string: url)) { phase in
                                        if case .success(let img) = phase {
                                            img.resizable().scaledToFit()
                                        } else {
                                            ProgressView()
                                        }
                                    }
                                    .frame(maxWidth: 180, maxHeight: 220)
                                    .clipShape(RoundedRectangle(cornerRadius: 12))
                                }
                                .buttonStyle(.plain)
                            } else {
                                Text(msg.content ?? "")
                                    .font(.footnote)
                                    .padding(10)
                                    .background(mine ? BiliPalette.rose.opacity(0.18) : Color(.tertiarySystemFill), in: RoundedRectangle(cornerRadius: 12))
                            }
                            if !mine { Spacer() }
                        }
                        .contextMenu {
                            if let text = msg.content, !text.isEmpty, Self.imageURL(from: msg) == nil {
                                Button {
                                    UIPasteboard.general.string = text
                                } label: { Label("复制消息", systemImage: "doc.on.doc") }
                            }
                            if mine, msg.msgKey != nil {
                                Button(role: .destructive) {
                                    Task { await model.withdraw(msg) }
                                } label: { Label("撤回消息", systemImage: "arrow.uturn.backward") }
                            }
                        }
                    }
                }
                .padding(14)
            }
            ScrollView(.horizontal, showsIndicators: false) {
                HStack(spacing: 8) {
                    ForEach(["😂", "👍", "❤️", "收到", "好的", "谢谢", "晚安", "在吗", "？"], id: \.self) { item in
                        Button {
                            model.draft += item
                        } label: {
                            Text(item).font(.caption)
                                .padding(.horizontal, 10).padding(.vertical, 5)
                                .background(.ultraThinMaterial, in: Capsule())
                        }
                        .buttonStyle(.plain)
                    }
                }
                .padding(.horizontal, 12)
            }
            if let error = model.errorMessage {
                Text(error).font(.caption).foregroundStyle(.orange).padding(.horizontal, 12)
            }
            HStack(spacing: 8) {
                PhotosPicker(selection: $pickerItem, matching: .images) {
                    Image(systemName: "photo.on.rectangle").foregroundStyle(BiliPalette.sky)
                }
                .disabled(model.sendingImage)
                TextField("发送消息…", text: $model.draft)
                    .textFieldStyle(.roundedBorder)
                if model.sendingImage {
                    ProgressView().scaleEffect(0.7)
                } else {
                    Button { Task { await model.send() } } label: {
                        Image(systemName: "paperplane.fill").foregroundStyle(BiliPalette.rose)
                    }
                }
            }
            .padding(12)
        }
        .navigationTitle(session.accountInfo?.name ?? "私信")
        .navigationBarTitleDisplayMode(.inline)
        .sheet(item: $previewImage) { item in
            DynamicImagePreviewSheet(url: item.url)
        }
        .onChange(of: pickerItem) { _, item in
            guard let item else { return }
            Task {
                if let data = try? await item.loadTransferable(type: Data.self), let image = UIImage(data: data) {
                    await model.sendImage(image)
                }
                pickerItem = nil
            }
        }
    }

    /// 解析私信图片消息 content JSON 中的 url
    private static func imageURL(from msg: IMMessage) -> String? {
        guard let content = msg.content, let data = content.data(using: .utf8),
              let obj = try? JSONSerialization.jsonObject(with: data) as? [String: Any],
              let url = obj["url"] as? String, url.hasPrefix("http") else { return nil }
        return url
    }
}
