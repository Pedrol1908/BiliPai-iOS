import SwiftUI

/// 登录活动（对齐上游 LoginActivitySettingsScreen 的 iOS 等效实现：展示当前账号与本地凭证状态，支持刷新账号信息与退出登录）
struct LoginActivityView: View {
    let api: BiliAPI
    @ObservedObject var vault: CredentialVault
    @State private var status: String?

    var body: some View {
        Form {
            Section("当前账号") {
                if vault.isLoggedIn, let profile = vault.profile {
                    LabeledContent("昵称", value: profile.name)
                    LabeledContent("UID", value: "\(profile.mid)")
                } else {
                    Text("未登录").foregroundStyle(.secondary)
                }
            }
            Section("本地凭证状态") {
                cookieRow("SESSDATA", present: vault.cookies["SESSDATA"] != nil)
                cookieRow("bili_jct（CSRF）", present: vault.cookies["bili_jct"] != nil)
                cookieRow("DedeUserID", present: vault.cookies["DedeUserID"] != nil)
                cookieRow("buvid3", present: vault.cookies["buvid3"] != nil)
                cookieRow("buvid4", present: vault.cookies["buvid4"] != nil)
            }
            Section("操作") {
                Button {
                    Task {
                        await api.refreshProfile()
                        status = "已刷新账号信息"
                    }
                } label: {
                    Label("刷新账号信息", systemImage: "arrow.clockwise")
                }
                Button(role: .destructive) {
                    vault.signOut()
                    status = "已退出登录"
                } label: {
                    Label("退出登录", systemImage: "rectangle.portrait.and.arrow.right")
                }
                .disabled(!vault.isLoggedIn)
                if let status {
                    Text(status).font(.caption).foregroundStyle(.secondary)
                }
            }
            Section("说明") {
                Text("登录 Cookie 仅保存在本机 UserDefaults，不会上传到任何第三方服务器。")
                    .font(.caption2).foregroundStyle(.secondary)
            }
        }
        .navigationTitle("登录活动")
        .navigationBarTitleDisplayMode(.inline)
    }

    private func cookieRow(_ title: String, present: Bool) -> some View {
        HStack {
            Text(title).font(.subheadline)
            Spacer()
            Label(present ? "已存在" : "缺失", systemImage: present ? "checkmark.circle.fill" : "xmark.circle")
                .font(.caption.weight(.semibold))
                .foregroundStyle(present ? Color.green : Color.orange)
        }
    }
}
