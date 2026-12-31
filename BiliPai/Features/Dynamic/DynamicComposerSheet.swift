import SwiftUI

/// 发布纯文本动态弹窗（对齐上游 createDynamic / dynamic_svr create）
struct DynamicComposerSheet: View {
    let api: BiliAPI
    let vault: CredentialVault
    let onPosted: () -> Void
    @State private var content = ""
    @State private var posting = false
    @State private var errorMessage: String?
    @Environment(\.dismiss) private var dismiss

    var body: some View {
        NavigationStack {
            Form {
                Section("发布动态") {
                    TextEditor(text: $content)
                        .frame(minHeight: 140)
                        .font(.subheadline)
                    HStack {
                        Spacer()
                        Text("\(content.count)/1000").font(.caption2).foregroundStyle(content.count > 1000 ? Color.orange : Color.secondary)
                    }
                }
                if let errorMessage {
                    Section {
                        Text(errorMessage).font(.caption).foregroundStyle(.orange)
                    }
                }
            }
            .navigationTitle("发动态")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .topBarLeading) { Button("取消") { dismiss() } }
                ToolbarItem(placement: .topBarTrailing) {
                    Button { post() } label: {
                        if posting { ProgressView() } else { Text("发布").bold() }
                    }
                    .disabled(posting || content.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty || content.count > 1000)
                }
            }
        }
    }

    private func post() {
        let trimmed = content.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmed.isEmpty else { errorMessage = "请输入动态内容"; return }
        posting = true
        errorMessage = nil
        Task {
            do {
                _ = try await api.createDynamic(content: trimmed)
                posting = false
                onPosted()
                dismiss()
            } catch {
                posting = false
                errorMessage = error.localizedDescription
            }
        }
    }
}
