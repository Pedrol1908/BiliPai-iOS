import SwiftUI

/// 播放设置（适配上游 PlaybackSettingsScreen 的常用播放行为选项）
struct PlaybackSettingsView: View {
    @ObservedObject var vault: CredentialVault
    @ObservedObject private var speedStore = SpeedOptionsStore.shared

    private var speedChoices: [Double] {
        var list = speedStore.options
        if !list.contains(where: { abs($0 - vault.defaultRate) < 0.001 }) { list.append(vault.defaultRate); list.sort() }
        return list
    }

    var body: some View {
        Form {
            Section("清晰度与倍速") {
                Picker("默认清晰度", selection: $vault.preferredQuality) {
                    Text("1080P+（112）").tag(112)
                    Text("1080P（80）").tag(80)
                    Text("720P（64）").tag(64)
                    Text("480P（32）").tag(32)
                }
                Picker("默认倍速", selection: $vault.defaultRate) {
                    ForEach(speedChoices, id: \.self) { rate in
                        Text(String(format: "%.2gx", rate)).tag(rate)
                    }
                }
                Text("默认倍速选项来自「倍速菜单管理」，可在个人页的速度设置中增删。")
                    .font(.caption).foregroundStyle(.secondary)
            }
            Section("播放行为") {
                Toggle("打开视频自动播放", isOn: $vault.autoPlayOnOpen)
                Toggle("自动连播下一P", isOn: $vault.autoPlayNext)
                Toggle("后台播放", isOn: $vault.backgroundPlayback)
                Toggle("长按画面 2 倍速", isOn: $vault.longPressSpeed)
                Toggle("首页显示继续播放卡片", isOn: $vault.startupAutoPlay)
            }
            Section("说明") {
                Text("这些设置保存于本机登录配置中，登录后立即生效；打开视频时自动播放、后台播放与连播行为按当前开关执行。")
                    .font(.caption).foregroundStyle(.secondary)
            }
        }
        .navigationTitle("播放设置")
        .navigationBarTitleDisplayMode(.inline)
    }
}
