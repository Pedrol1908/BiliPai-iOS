import SwiftUI

struct CredentialImportSheet: View {
    @ObservedObject var vault: CredentialVault
    let onDone: () -> Void
    @State private var rawCookie = ""
    @State private var status = "粘贴浏览器中的 Cookie 请求头，例如 SESSDATA=...; bili_jct=...; DedeUserID=..."

    var body: some View {
        NavigationStack {
            VStack(alignment: .leading, spacing: 14) {
                Text("导入 Cookie 登录").font(.title3.weight(.bold))
                Text(status).font(.footnote).foregroundStyle(.secondary)
                TextEditor(text: $rawCookie)
                    .frame(minHeight: 140)
                    .padding(8)
                    .background(Color(.tertiarySystemFill), in: RoundedRectangle(cornerRadius: 12))
                Button("保存并登录") {
                    vault.absorbCookieHeader(rawCookie)
                    if vault.isLoggedIn {
                        status = "已导入 SESSDATA，正在刷新账号信息"
                        Task { await BiliAPI(vault: vault).refreshProfile() }
                        onDone()
                    } else {
                        status = "未检测到 SESSDATA，请检查 Cookie 内容"
                    }
                }
                .buttonStyle(.borderedProminent)
                .tint(BiliPalette.rose)
                .disabled(rawCookie.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty)
                Spacer()
            }
            .padding(18)
            .navigationTitle("Cookie 导入")
            .toolbar { ToolbarItem(placement: .topBarTrailing) { Button("关闭", action: onDone) } }
        }
    }
}