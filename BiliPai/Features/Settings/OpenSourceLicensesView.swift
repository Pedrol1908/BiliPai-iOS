import SwiftUI

struct OpenSourceLicenseEntry: Identifiable {
    let id = UUID()
    let name: String
    let license: String
    let description: String
    let url: String?
}

/// 开源许可与第三方组件（适配上游 OpenSourceLicensesScreen，按 iOS 实际依赖整理）
struct OpenSourceLicensesView: View {
    private let upstream: [OpenSourceLicenseEntry] = [
        OpenSourceLicenseEntry(name: "BiliPai（上游 jay3-yy/BiliPai）", license: "GPL-3.0", description: "Android 版 BiliPai 的功能与界面参考，本工程为其独立编写的 iOS Swift 等效实现。", url: "https://github.com/jay3-yy/BiliPai")
    ]

    private let systemFrameworks: [OpenSourceLicenseEntry] = [
        OpenSourceLicenseEntry(name: "SwiftUI", license: "Apple SDK License", description: "声明式界面与状态管理。", url: nil),
        OpenSourceLicenseEntry(name: "UIKit", license: "Apple SDK License", description: "视图桥接、剪贴板、相册保存、系统设置跳转。", url: nil),
        OpenSourceLicenseEntry(name: "AVFoundation / AVKit", license: "Apple SDK License", description: "DASH 双流播放、字幕、画中画、离线音视频与本地音乐。", url: nil),
        OpenSourceLicenseEntry(name: "CoreImage / CoreMedia", license: "Apple SDK License", description: "视频截图、画面处理与时间轴操作。", url: nil),
        OpenSourceLicenseEntry(name: "Photos / PhotosUI", license: "Apple SDK License", description: "相册读写权限、图片多选与视频保存。", url: nil),
        OpenSourceLicenseEntry(name: "JavaScriptCore", license: "Apple SDK License", description: "信息流过滤与弹幕过滤 JS 插件运行时。", url: nil),
        OpenSourceLicenseEntry(name: "UserNotifications", license: "Apple SDK License", description: "消息通知权限与通知设置。", url: nil),
        OpenSourceLicenseEntry(name: "CryptoKit", license: "Apple SDK License", description: "WBI 签名与哈希计算。", url: nil),
        OpenSourceLicenseEntry(name: "UniformTypeIdentifiers", license: "Apple SDK License", description: "文件类型识别与本地导入导出。", url: nil),
        OpenSourceLicenseEntry(name: "MediaPlayer / WidgetKit / AppIntents", license: "Apple SDK License", description: "锁屏正在播放、小组件与系统快捷指令集成。", url: nil),
        OpenSourceLicenseEntry(name: "Network / Compression", license: "Apple SDK License", description: "网络请求与 gRPC 压缩消息解码。", url: nil)
    ]

    var body: some View {
        List {
            Section("上游项目") {
                ForEach(upstream) { entry in
                    row(entry)
                }
            }
            Section("Apple 系统框架（无第三方 SDK）") {
                ForEach(systemFrameworks) { entry in
                    row(entry)
                }
            }
            Section {
                Text("本应用遵循上游开源与署名要求，分发时请保留版权声明与许可信息。")
                    .font(.caption).foregroundStyle(.secondary)
            }
        }
        .listStyle(.insetGrouped)
        .navigationTitle("开源许可")
        .navigationBarTitleDisplayMode(.inline)
    }

    private func row(_ entry: OpenSourceLicenseEntry) -> some View {
        VStack(alignment: .leading, spacing: 4) {
            HStack(spacing: 8) {
                Text(entry.name).font(.subheadline.weight(.semibold))
                Spacer()
                Text(entry.license)
                    .font(.caption2.weight(.semibold))
                    .padding(.horizontal, 6).padding(.vertical, 2)
                    .background(BiliPalette.rose.opacity(0.14), in: Capsule())
                    .foregroundStyle(BiliPalette.rose)
            }
            if !entry.description.isEmpty {
                Text(entry.description).font(.caption).foregroundStyle(.secondary)
            }
            if let urlString = entry.url, let url = URL(string: urlString) {
                Link("项目地址", destination: url).font(.caption2)
            }
        }
        .padding(.vertical, 2)
    }
}
