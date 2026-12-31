import SwiftUI

@MainActor
final class MessageModel: ObservableObject {
    @Published private(set) var sessions: [IMSession] = []
    @Published private(set) var messages: [IMMessage] = []
    @Published var activeSession: IMSession?
    @Published var draft = ""
    @Published private(set) var loading = false
    @Published private(set) var errorMessage: String?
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

    func open(_ session: IMSession) async {
        activeSession = session
        guard let talker = session.talker_id?.value else { return }
        do { messages = try await api.imMessages(talkerID: talker) }
        catch { errorMessage = error.localizedDescription }
    }

    func send() async {
        let text = draft.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !text.isEmpty, let talker = activeSession?.talker_id?.value else { return }
        do {
            _ = try await api.imSend(talkerID: talker, text: text)
            draft = ""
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
                    List(model.sessions) { session in
                        Button {
                            Task { await model.open(session) }
                        } label: {
                            HStack(spacing: 10) {
                                AsyncImage(url: URL(string: session.account_info?.face ?? "")) { phase in
                                    if case .success(let img) = phase { img.resizable().scaledToFill() }
                                    else { Circle().fill(BiliPalette.brandGradient) }
                                }
                                .frame(width: 44, height: 44)
                                .clipShape(Circle())
                                VStack(alignment: .leading, spacing: 4) {
                                    Text(session.account_info?.name ?? "会话").font(.subheadline.weight(.semibold))
                                    Text(session.last_msg?.content ?? "").font(.caption).foregroundStyle(.secondary).lineLimit(1)
                                }
                                Spacer()
                                if let unread = session.unread_count?.value, unread > 0 {
                                    PillTag(text: "\(unread)", tint: BiliPalette.rose)
                                }
                            }
                        }
                        .buttonStyle(.plain)
                    }
                    .listStyle(.plain)
                }
            }
            .navigationTitle("消息")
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
                        let mine = msg.sender_uid?.value == vault.profile?.mid
                        HStack {
                            if mine { Spacer() }
                            Text(msg.content ?? "")
                                .font(.footnote)
                                .padding(10)
                                .background(mine ? BiliPalette.rose.opacity(0.18) : Color(.tertiarySystemFill), in: RoundedRectangle(cornerRadius: 12))
                            if !mine { Spacer() }
                        }
                    }
                }
                .padding(14)
            }
            HStack(spacing: 8) {
                TextField("发送消息…", text: $model.draft)
                    .textFieldStyle(.roundedBorder)
                Button { Task { await model.send() } } label: {
                    Image(systemName: "paperplane.fill").foregroundStyle(BiliPalette.rose)
                }
            }
            .padding(12)
        }
        .navigationTitle(session.account_info?.name ?? "私信")
        .navigationBarTitleDisplayMode(.inline)
    }
}