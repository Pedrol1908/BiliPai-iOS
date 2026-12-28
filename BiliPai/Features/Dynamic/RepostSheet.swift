import SwiftUI

@MainActor
final class RepostModel: ObservableObject {
    @Published var comment = ""
    @Published private(set) var submitting = false
    @Published private(set) var success = false
    @Published private(set) var result: String?
    private let api: BiliAPI
    private let vault: CredentialVault
    let dynamicID: String

    init(api: BiliAPI, vault: CredentialVault, dynamicID: String) {
        self.api = api
        self.vault = vault
        self.dynamicID = dynamicID
    }

    func submit() async {
        guard vault.isLoggedIn else { result = "请先登录后再转发"; success = false; return }
        guard !dynamicID.hasPrefix("card-") else { result = "该动态缺少 ID，无法转发"; success = false; return }
        submitting = true
        result = nil
        do {
            _ = try await api.repostDynamic(dynamicID: dynamicID, content: comment)
            success = true
            result = "已转发到动态"
            comment = ""
        } catch {
            success = false
            result = error.localizedDescription
        }
        submitting = false
    }
}

/// 转发动态（适配上游 repostDynamic / buildDynamicRepostRequest）
struct RepostSheet: View {
    let entry: DynamicEntry
    let api: BiliAPI
    let vault: CredentialVault
    @StateObject private var model: RepostModel
    @Environment(\.dismiss) private var dismiss

    init(entry: DynamicEntry, api: BiliAPI, vault: CredentialVault) {
        self.entry = entry
        self.api = api
        self.vault = vault
        _model = StateObject(wrappedValue: RepostModel(api: api, vault: vault, dynamicID: entry.id))
    }

    var body: some View {
        NavigationStack {
            Form {
                Section("转发内容") {
                    TextField("说点什么（可留空）", text: $model.comment, axis: .vertical)
                        .lineLimit(3...6)
                    if let result = model.result {
                        Text(result).font(.caption).foregroundStyle(model.success ? .green : .orange)
                    }
                }
                Section {
                    Button {
                        Task { await model.submit() }
                    } label: {
                        HStack {
                            Spacer()
                            if model.submitting { ProgressView().scaleEffect(0.8) }
                            Text("转发到动态").font(.subheadline.weight(.semibold))
                            Spacer()
                        }
                    }
                    .disabled(model.submitting)
                }
            }
            .navigationTitle("转发动态")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar { ToolbarItem(placement: .topBarTrailing) { Button("完成") { dismiss() } } }
        }
    }
}