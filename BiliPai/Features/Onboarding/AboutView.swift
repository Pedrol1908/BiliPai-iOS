import SwiftUI

struct AboutView: View {
    @State private var agreed = UserDefaults.standard.bool(forKey: "bilipai.agreed")
    @Environment(\.dismiss) private var dismiss

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 18) {
                    HStack(spacing: 12) {
                        RoundedRectangle(cornerRadius: 14, style: .continuous)
                            .fill(BiliPalette.brandGradient)
                            .frame(width: 56, height: 56)
                            .overlay(Image(systemName: "play.fill").font(.title).foregroundStyle(.white))
                        VStack(alignment: .leading) {
                            Text("BiliPai iOS").font(.title2.weight(.bold))
                            Text("原生 SwiftUI 重写 · 由 DSH 构建").font(.caption).foregroundStyle(.secondary)
                        }
                    }
                    SectionCard(title: "隐私说明", body: "登录 Cookie、观看历史与离线缓存仅保存在本机 UserDefaults / Documents，不上传任何第三方服务器。网络请求直接访问 B 站公开接口。")
                    SectionCard(title: "开源许可", body: "上游 BiliPai 采用 GPLv3。本 iOS 实现为独立编写的 Swift 代码，同样遵循开源与署名要求，分发时请保留版权声明。")
                    SectionCard(title: "第三方组件", body: "仅使用 Apple 系统框架：SwiftUI、AVFoundation、AVKit、CryptoKit、CoreImage、WidgetKit、AppIntents、MediaPlayer、Compression。无第三方 SDK。")
                    Toggle("我已阅读并同意上述说明", isOn: $agreed)
                        .onChange(of: agreed) { _, newValue in UserDefaults.standard.set(newValue, forKey: "bilipai.agreed") }
                    if agreed {
                        Button("开始使用") { dismiss() }
                            .buttonStyle(.borderedProminent)
                            .tint(BiliPalette.rose)
                    }
                }
                .padding(16)
            }
            .navigationTitle("关于与隐私")
        }
    }
}

private struct SectionCard: View {
    let title: String
    let body: String
    var body: some View {
        VStack(alignment: .leading, spacing: 6) {
            Text(title).font(.subheadline.weight(.semibold))
            Text(body).font(.footnote).foregroundStyle(.secondary)
        }
        .padding(14)
        .frame(maxWidth: .infinity, alignment: .leading)
        .glassSurface(radius: 14)
    }
}