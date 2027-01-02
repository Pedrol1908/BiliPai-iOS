import SwiftUI
import UIKit

/// 诊断信息页（性能/存储/规则数量诊断的 iOS 等效实现）
@MainActor
struct DiagnosticsView: View {
    @ObservedObject private var appearance = AppearanceSettings.shared
    @State private var status: String?

    private var versionText: String {
        let version = Bundle.main.infoDictionary?["CFBundleShortVersionString"] as? String ?? "1.0"
        let build = Bundle.main.infoDictionary?["CFBundleVersion"] as? String ?? "1"
        return "\(version) (\(build))"
    }

    private var searchHistoryCount: Int {
        (UserDefaults.standard.stringArray(forKey: "bilipai.search.history") ?? []).count
    }

    private var downloadCount: Int { DownloadManager.shared?.records.count ?? 0 }

    private var diagnosticsText: String {
        """
        BiliPai iOS 诊断信息
        版本：\(versionText)
        设备：\(UIDevice.current.model) / \(UIDevice.current.systemName) \(UIDevice.current.systemVersion)
        缓存占用：\(ByteCountFormatter.string(fromByteCount: appearance.cacheSizeBytes, countStyle: .file))
        离线任务：\(downloadCount)
        过滤规则：\(appearance.filterStore.rules.count)
        JS 插件：\(JSPluginRuntime.shared.pluginNames.count)
        评论屏蔽作者：\(CommentBlockStore.shared.authors.count)
        评论屏蔽关键词：\(CommentBlockStore.shared.keywords.count)
        弹幕屏蔽词：\(DanmakuFilterStore.shared.keywords.count)
        搜索历史：\(searchHistoryCount)
        策略注册：\(PolicyIntegrationRegistry.moduleCount) 个模块 / \(PolicyIntegrationRegistry.totalSymbolCount) 项
        """
    }

    var body: some View {
        Form {
            Section("应用信息") {
                LabeledContent("版本", value: versionText)
                LabeledContent("设备", value: "\(UIDevice.current.model)")
                LabeledContent("系统", value: "\(UIDevice.current.systemName) \(UIDevice.current.systemVersion)")
            }
            Section("存储") {
                LabeledContent("缓存占用", value: ByteCountFormatter.string(fromByteCount: appearance.cacheSizeBytes, countStyle: .file))
                LabeledContent("离线任务", value: "\(downloadCount)")
            }
            Section("规则与记录") {
                LabeledContent("信息流过滤规则", value: "\(appearance.filterStore.rules.count)")
                LabeledContent("JS 过滤插件", value: "\(JSPluginRuntime.shared.pluginNames.count)")
                LabeledContent("评论屏蔽作者", value: "\(CommentBlockStore.shared.authors.count)")
                LabeledContent("评论屏蔽关键词", value: "\(CommentBlockStore.shared.keywords.count)")
                LabeledContent("弹幕屏蔽词", value: "\(DanmakuFilterStore.shared.keywords.count)")
                LabeledContent("搜索历史", value: "\(searchHistoryCount)")
            }
                Section("策略模块接入") {
                LabeledContent("策略注册表", value: "\(PolicyIntegrationRegistry.moduleCount) 个模块 / \(PolicyIntegrationRegistry.totalSymbolCount) 项")
            }
            Section("操作") {
                Button {
                    UIPasteboard.general.string = diagnosticsText
                    status = "诊断信息已复制"
                } label: {
                    Label("复制诊断信息", systemImage: "doc.on.doc")
                }
                Button(role: .destructive) {
                    appearance.clearImageCache()
                    appearance.clearNetworkCache()
                    status = "缓存已清理"
                } label: {
                    Label("清理缓存", systemImage: "trash")
                }
                if let status {
                    Text(status).font(.caption).foregroundStyle(.secondary)
                }
            }
        }
        .navigationTitle("诊断信息")
        .navigationBarTitleDisplayMode(.inline)
    }
}
